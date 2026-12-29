local G=assert(loadfile("src/ShipYard/Scripts/sy_moon_glb.lua"))()

-- One synthetic triangle shared by two materials, interleaved attributes,
-- two index widths and nonzero offsets into the index view.
local function point(x,y,s)
    return string.pack("<ffffffffffff",x,y,7, 0,0,1, 1,0,0,s, x/10,y/10)
end
local verts=point(0,0,1)..point(10,0,-1)..point(0,5,1)
local function build(last)
    local json=[[
    {"asset":{"version":"2.0"},"buffers":[{"byteLength":164}],
     "bufferViews":[{"buffer":0,"byteLength":144,"byteStride":48},
                    {"buffer":0,"byteOffset":144,"byteLength":20}],
     "accessors":[
      {"bufferView":0,"type":"VEC3","count":3,"componentType":5126},
      {"bufferView":0,"type":"VEC3","count":3,"componentType":5126,"byteOffset":12},
      {"bufferView":0,"type":"VEC4","count":3,"componentType":5126,"byteOffset":24},
      {"bufferView":0,"type":"VEC2","count":3,"componentType":5126,"byteOffset":40},
      {"bufferView":1,"type":"SCALAR","count":3,"componentType":5123,"byteOffset":2},
      {"bufferView":1,"type":"SCALAR","count":3,"componentType":5125,"byteOffset":8}],
     "materials":[{"name":"Plate A"},{"name":"Plate \"B\""}],
     "meshes":[{"primitives":[
      {"attributes":{"POSITION":0,"NORMAL":1,"TANGENT":2,"TEXCOORD_0":3},"indices":4,"material":0},
      {"attributes":{"POSITION":0,"NORMAL":1,"TANGENT":2,"TEXCOORD_0":3},"indices":5,"mode":4,"material":1}
     ]}]}
    ]]
    json=json..string.rep(" ",(-#json)%4)
    local bin=verts..string.pack("<I2I2I2I2I4I4I4",99, 0,1,2, 1,2,last)
    return string.pack("<c4I4I4I4c4","glTF",2,28+#json+#bin,#json,"JSON")..json..
        string.pack("<I4c4",#bin,"BIN\0")..bin
end
local bytes=build(0)
local sections=G.read(bytes)
local a,b=sections[1],sections[2]
assert(#sections==2 and a.material=="Plate A" and b.material=='Plate "B"')
assert(table.concat(a.indices,",")=="0,1,2" and table.concat(b.indices,",")=="1,2,0")
assert(a.vertices[2].X==10 and a.vertices[3].Y==7 and a.vertices[3].Z==5)
assert(a.normals[1].Y==1 and a.normals[1].Z==0 and b.uv[3].Y==.5)
assert(a.tangents[1].TangentX.X==1 and not a.tangents[1].bFlipTangentY and b.tangents[2].bFlipTangentY)
assert(not pcall(G.read,bytes:sub(1,-2)))
assert(not pcall(G.read,build(3)))
assert(not pcall(G.read,(bytes:gsub('"byteStride":48','"byteStride":49'))))
assert(not pcall(G.read,(bytes:gsub('"mode":4','"mode":1'))))
print("Moonpool runtime GLB sections, transforms and rejection checks passed")
