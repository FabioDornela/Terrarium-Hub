const fs = require('fs')
process.chdir(__dirname)

const read = path => fs.readFileSync(path, 'utf8').trim()
const bundle = names => names.map(name =>
    'local ' + name + ' = (function()\n' + read('src/' + name + '.lua') + '\nend)()\n'
).join('')
const header = '-- Terrarium 1.3 dev | local quest controller | no external downloads\n'
const runtime = header + bundle(['Core','Planner','Report','Routes','Farm','Level'])
const app = read('src/App.lua')
const release = runtime + app + '\n'
for (const pattern of ['Large buttons','Manual Balance','local Group =','local Secrets =','P.step(', 'Planner.next(', 'FireServer(', 'InvokeServer(', 'loadstring(']) {
    if (release.includes(pattern)) throw new Error('Unexpected runtime content ' + pattern)
}
fs.writeFileSync('Farol.lua', release)
const tests = [
    runtime,
    'local total=0',
    'local function eq(a,b) total=total+1 assert(a==b,"check "..total..": "..tostring(a).." vs "..tostring(b)) end',
    'do',bundle(['Secrets','Group']),read('tests/legacy.lua'),'end',
    read('tests/logic.lua'),
    read('tests/level.lua'),
    'print("Logic and controller checks",total)',
    read('tests/mock.lua'),
    'local function mount()',app,'end',
    read('tests/ui.lua')
]
fs.writeFileSync('checks.test.lua', tests.join('\n')+'\n')
