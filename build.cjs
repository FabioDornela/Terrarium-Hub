const fs=require('fs'), path=require('path')
process.chdir(__dirname)
const read=f=>fs.readFileSync(f,'utf8').trim()
let common='-- Farol 1.1 | local planner | no external downloads\n'
for(const m of ['Core','Secrets','Planner','Group','Report'])
    common+='local '+m+' = (function()\n'+read('src/'+m+'.lua')+'\nend)()\n'
const app=read('src/App.lua')
fs.writeFileSync('Farol.lua',common+app+'\n')
fs.writeFileSync('checks.test.lua',common+read('tests/logic.lua')+'\n'+read('tests/mock.lua')+'\nlocal function mount()\n'+app+'\nend\n'+read('tests/ui.lua')+'\n')

