// Read the Markdown drafts locally. This tool has no network or write operations.
import { readdirSync, readFileSync } from 'node:fs'
import { dirname, join, posix } from 'node:path'
import { fileURLToPath } from 'node:url'
import assert from 'node:assert/strict'

const here = dirname(fileURLToPath(import.meta.url))
const root = dirname(here)
const main = 'https://github.com/Janglinator/tlc-shipyard/blob/main/'
const files = readdirSync(here).filter(name => /^\d\d-.*\.md$/.test(name)).sort()
const docs = new Map()
const issues = new Map()

function read(path) {
  if (!docs.has(path)) docs.set(path, readFileSync(join(root, path), 'utf8').replaceAll('\r', ''))
  return docs.get(path)
}

function publicLink(source, target) {
  if (/^https?:\/\//.test(target)) return target
  const [file, anchor] = target.split('#')
  const path = file ? posix.join(posix.dirname(source), file) : source
  assert(!path.startsWith('../') && !posix.isAbsolute(path), 'Link outside project in ' + source)
  const text = read(path)
  if (anchor) {
    const headings = [...text.matchAll(/^#+ (.+)$/gm)].map(m =>
      m[1].toLowerCase().replace(/[^\p{Letter}\p{Number} _-]/gu, '').replaceAll(' ', '-'))
    assert(headings.includes(anchor), 'Missing heading in ' + path + ' for ' + target)
  }
  return main + path + (anchor ? '#' + anchor : '')
}

function parse(file) {
  const source = 'planning/' + file
  const [intro, ...sections] = read(source).trim().split(/^## /m)
  const milestone = intro.split('\n')[0].slice(2)
  assert(milestone.startsWith('M' + Number(file.slice(0, 2)) + ' · '), 'Bad milestone in ' + file)
  assert(sections.length, 'Empty milestone in ' + file)
  for (const section of sections) {
    const [id, heading, meta, ...parts] = section.trim().split(/\n\n+/)
    assert(/^SY-\d{3}$/.test(id) && id[3] === file[1], 'Unexpected identifier ' + id)
    assert(!issues.has(id), 'Duplicate ' + id)
    assert(/^\*\*.+\*\*$/.test(heading), 'Missing title for ' + id)
    const title = '[' + id + '] ' + heading.slice(2, -2)
    const [priority, kind, area] = meta.split(' · ')
    assert(/^P[01]$/.test(priority) && area, 'Missing labels for ' + id)
    assert(['Task', 'Feature', 'Bug', 'Research', 'Decision', 'Test'].includes(kind), 'Unknown kind for ' + id)
    const type = ['Research', 'Decision', 'Test'].includes(kind) ? 'Task' : kind
    const labels = ['priority:' + priority, 'area:' + area.toLowerCase()]
    if (type !== kind) labels.push(kind.toLowerCase())
    const dependencyLine = parts.find(p => p.startsWith('**Depends on** '))
    const dependencies = [...(dependencyLine || '').matchAll(/\[(SY-\d{3})\]/g)].map(m => m[1])
    assert(dependencyLine === '**Depends on** None' || dependencies.length, 'Check dependencies for ' + id)
    const bodyText = parts.join('\n\n')
    assert(/\*\*Reference\*\* \[/.test(bodyText) && /\[T\d\d\]\(playtests\.md#t\d\d\)/.test(bodyText),
      'Missing requirement or test for ' + id)
    assert((bodyText.match(/^- \[ \] /gm) || []).length >= 2, 'Missing acceptance checks for ' + id)
    const body = bodyText.replace(/\]\(([^)]+)\)/g, (_, link) => '](' + publicLink(source, link) + ')')
    issues.set(id, { id, title, milestone, type, labels, dependencies, body })
  }
}

// Keep the review order predictable even when two branches of work can proceed together.
const ordered = new Map()
const active = new Set()
function visit(id) {
  if (ordered.has(id)) return
  assert(issues.has(id), 'Unknown dependency ' + id)
  assert(!active.has(id), 'Circular dependency at ' + id)
  active.add(id)
  const item = issues.get(id)
  for (const dep of item.dependencies) visit(dep)
  active.delete(id)
  ordered.set(id, item)
}

assert(files.length, 'No milestones found')
files.forEach(parse)
for (const id of issues.keys()) visit(id)
const [mode, filter, ...more] = process.argv.slice(2)
const all = [...ordered.values()]
if (!mode) {
  for (const item of all) console.log(item.labels[0], item.title)
  console.log(all.length + ' work items in ' + files.length + ' milestones')
} else if (mode === '--json' && !more.length) {
  const selected = filter ? all.filter(item => item.milestone.split(' ')[0] === filter) : all
  assert(selected.length, 'No drafts for ' + filter)
  console.log(JSON.stringify(selected, null, 2))
} else if (issues.has(mode) && !filter) {
  const item = issues.get(mode)
  console.log([item.title, item.milestone, [item.type, ...item.labels].join(' · '), '', item.body].join('\n'))
} else {
  console.error('Usage: node planning/issues.mjs [SY-005 | --json [M0]]')
  process.exitCode = 1
}
