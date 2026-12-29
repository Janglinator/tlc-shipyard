-- Runtime GLTFExporter, one StaticMesh exported at scale 1 (centimetres).
-- Read its local-space triangle sections only. No file or scene dependencies.
local G={}

-- The exporter writes a small JSON header followed by a much larger BIN chunk.
-- Keep parsing bounded to the header and never evaluate asset text as Lua.
local escapes={['"']='"',['\\']='\\',['/']='/',b='\b',f='\f',n='\n',r='\r',t='\t'}
local function header(s)
    local i=1
    local function peek()
        i=s:find("%S",i) or #s+1
        return s:sub(i,i)
    end
    local function quoted()
        assert(peek()=='"',"Expected GLB string")
        local start=i+1
        local result=""
        while true do
            local j=assert(s:find('["\\]',start),"Incomplete GLB string")
            result=result..s:sub(start,j-1)
            i=j+1
            if s:sub(j,j)=='"' then return result end
            local c=s:sub(i,i)
            if c=="u" then
                result=result..utf8.char(assert(tonumber(s:sub(i+1,i+4),16)))
                start=i+5
            else
                result=result..assert(escapes[c],"Invalid GLB escape")
                start=i+1
            end
        end
    end
    local function parse(depth)
        assert(depth<32,"GLB header too deep")
        local c=peek()
        if c=='"' then return quoted() end
        if c=="{" or c=="[" then
            local out,close={},c=="{" and "}" or "]"
            i=i+1
            if peek()==close then i=i+1 return out end
            while true do
                local key=#out+1
                if c=="{" then
                    key=quoted()
                    assert(peek()==":","Expected GLB field")
                    i=i+1
                end
                out[key]=parse(depth+1)
                local sep=peek()
                i=i+1
                if sep==close then return out end
                assert(sep==",","Expected GLB separator")
            end
        end
        local j=s:find("[%s},%]]",i) or #s+1
        local token=s:sub(i,j-1)
        i=j
        if token=="true" then return true end
        if token=="false" then return false end
        return assert(tonumber(token),"Unexpected GLB token")
    end
    local doc=parse(0)
    assert(peek()=="","Trailing GLB header data")
    return doc
end

local indexTypes={[5121]="<I1",[5123]="<I2",[5125]="<I4"}
local function vector(x,y,z) return {X=x,Y=z,Z=y} end
local function uv(u,v) return {X=u,Y=v} end
local function tangent(x,y,z,w)
    -- UE writes the original packed basis sign. Transform the axes back
    -- to the original left-handed space before reconstructing tangent Y.
    return {TangentX=vector(x,y,z),bFlipTangentY=w<0}
end
function G.read(bytes)
    local unpack=string.unpack
    local magic,version,length,size,kind=unpack("<c4I4I4I4c4",bytes)
    assert(magic=="glTF" and version==2 and length==#bytes and kind=="JSON","Expected GLB 2")
    local binSize,binType,base=unpack("<I4c4",bytes,21+size)
    assert(binType=="BIN\0" and base+binSize-1==length,"Missing GLB binary chunk")
    local doc=header(bytes:sub(21,20+size))
    assert(#doc.meshes==1 and #doc.buffers==1 and doc.buffers[1].byteLength<=binSize,"Expected one exported mesh")
    local function read(id,shape,format,make,n)
        local a=assert(doc.accessors[id+1],"Missing GLB accessor")
        local v=assert(doc.bufferViews[a.bufferView+1],"Missing GLB view")
        assert(v.buffer==0 and a.type==shape and not a.sparse and not a.normalized,"Unsupported GLB data")
        if make then
            assert(a.componentType==5126 and (not n or a.count==n),"Invalid GLB vertex attribute")
        else
            format=assert(indexTypes[a.componentType],"Invalid GLB index type")
        end
        local width=string.packsize(format)
        local stride=v.byteStride or width
        local offset,view=a.byteOffset or 0,v.byteOffset or 0
        assert(a.count>0 and stride>=width and offset>=0 and view>=0 and
            offset+(a.count-1)*stride+width<=v.byteLength and
            view+v.byteLength<=doc.buffers[1].byteLength,"GLB data out of bounds")
        local at,result=base+view+offset,{}
        for j=1,a.count do
            if make then
                result[j]=make(unpack(format,bytes,at))
            else
                local index=unpack(format,bytes,at)
                assert(index<n,"GLB index out of bounds")
                result[j]=index
            end
            at=at+stride
        end
        return result
    end
    local sections={}
    for i,p in ipairs(doc.meshes[1].primitives) do
        assert((p.mode or 4)==4,"Expected GLB triangles")
        local a=p.attributes
        local vertices=read(a.POSITION,"VEC3","<fff",vector)
        local n=#vertices
        -- Swapping Y/Z reverses winding. Retain the exporter's index order
        -- for Unreal's clockwise faces and the native top-left UV origin.
        local indices=read(p.indices,"SCALAR",nil,nil,n)
        assert(#indices%3==0,"Incomplete GLB triangle")
        sections[i]={vertices=vertices,indices=indices,
            normals=read(a.NORMAL,"VEC3","<fff",vector,n),
            uv=read(a.TEXCOORD_0,"VEC2","<ff",uv,n),
            tangents=read(a.TANGENT,"VEC4","<ffff",tangent,n),
            material=assert(doc.materials[p.material+1].name,"Missing GLB material name")}
    end
    assert(#sections>0,"GLB has no sections")
    return sections
end
return G
