const fs=require('fs'), path=require('path')
process.chdir(__dirname)
const read=f=>fs.readFileSync(f,'utf8').trim()
let common='-- Terrarium 1.2 | local planner | no external downloads\n'
for(const m of ['Core','Secrets','Planner','Group','Report'])
    common+='local '+m+' = (function()\n'+read('src/'+m+'.lua')+'\nend)()\n'
const app=read('src/App.lua')
const release=common.replace(/-- Pure planning sandbox[\s\S]*?return P\n/,'return P\n')
    .replace(/local Group = \(function\(\)[\s\S]*?\nend\)\(\)\n/,'')
fs.writeFileSync('Farol.lua',release+app+'\n')
fs.writeFileSync('checks.test.lua',common+read('tests/logic.lua')+'\n'+read('tests/mock.lua')+'\nlocal function mount()\n'+app+'\nend\n'+read('tests/ui.lua')+'\n')

