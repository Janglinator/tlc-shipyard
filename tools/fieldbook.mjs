// Generate an offline checklist from the same file reviewers see on GitHub.
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs'
import { strict as assert } from 'node:assert'

const read = file => readFileSync(new URL(file, import.meta.url), 'utf8').replaceAll('\r', '')
const [intro, ...sections] = read('../planning/fieldwork.md').trim().split('\n## ')
const ids = new Set()
const groups = sections.map(section => {
  const [title, lead, ...lines] = section.split('\n').filter(Boolean)
  const items = lines.map(line => {
    const match = /^- \[ \] \*\*([A-Z]\d+) · (.+?)\.\*\* (.+)$/.exec(line)
    assert(match, 'Unexpected checklist format: ' + line)
    const [, id, label, prompt] = match
    assert(!ids.has(id), 'Duplicate test ID ' + id)
    ids.add(id)
    return { id, label, prompt }
  })
  assert(items.length && title && lead)
  return { title, lead, items }
})
assert(groups.length && ids.has('A1') && ids.has('B9'))
const guide = intro.split('\n\n').slice(1).map(p => p.replaceAll('**', ''))
const data = JSON.stringify({guide, groups}).replaceAll('<', '\\u003c')
const template = read('fieldbook.html')
assert(template.includes('/*CHECKLIST*/'))
const output = new URL('../dist/ShipYard-Playtest.html', import.meta.url)
mkdirSync(new URL('.', output), { recursive: true })
writeFileSync(output, template.replace('/*CHECKLIST*/', () => data))
console.log(ids.size + ' checks in ' + groups.length + ' sections · dist/ShipYard-Playtest.html')
