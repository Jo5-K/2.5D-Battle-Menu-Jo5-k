package.path='./?.lua;./?/init.lua;'..package.path
local T=require('tests.modkit');local SDK=require('tests.modkit.sdk');local Loader=require('src.mods.Loader');local GV=require('src.core.GameVersion')
require('src.core.Version').engine='0.3.97'
local root=assert(os.getenv('PROJECT_ROOT'));local a,b='battle_menu_2d_jo5k','battle_menu_25d_jo5k'
local function read(p)local f=assert(io.open(p,'rb'));local s=f:read('*a');f:close();return s end
for _,game in ipairs({'emerald','ruby','sapphire','firered','leafgreen'})do
 GV.set(game);T.sdk.captureRuntime()
 local files={}
 for _,spec in ipairs({{'work/2d-battle-menu-api3/',a},{'work/25d-battle-menu/',b}})do
  local path=root..'/'..spec[1]..spec[2]
  local list=assert(io.popen('find "'..path..'" -type f'))
  for p in list:lines()do if p:match('%.lua$')or p:match('%.json$')then files['mods/'..spec[2]..'/'..p:sub(#path+2)]=read(p)end end;list:close()
 end
 local opts={mods={[a]=true,[b]=true},modOptions={[a]={gen3_battle=true},[b]={gen3_battle=true}}}
 files['options.lua']=require('src.core.SaveSerializer').encode(opts)
 local fs=SDK.memfs(files);local loader=Loader.new({fs=fs,generation=3,version=game})
 local owner={data=SDK.gen3Data(),mods=loader,save={version=game,options=opts},generation=3};loader.game=owner
 assert(loader:load(owner.data));for _,e in ipairs(loader.errors)do print(e.message or e.error or tostring(e))end
 local two=assert(loader.exports[a]and loader.exports[a].gen3,'2D loaded');local three=assert(loader.exports[b]and loader.exports[b].gen3,'2.5D loaded')
 assert(two.battleMode()==b and three.battleMode()==b,'deterministic tie: one active mode')
 assert(three.setBattleMode('2d'));assert(two.battleMode()==a and not loader.modOptions[b].gen3_battle,'2D disables only 2.5D presentation')
 assert(two.setBattleMode('2.5d'));assert(three.battleMode()==b and not loader.modOptions[a].gen3_battle,'2.5D disables only 2D presentation')
 local calls=0;loader.hooks:call('input.step',function()calls=calls+1 end,owner,.05);assert(calls==1,'native update once')
 loader.events:emit('battle.started',{battle={player={mon={species=4}},enemy={mon={species=16}}}})
 for i=1,100 do loader.hooks:call('input.step',function()end,owner,.05)end
 local d=three.diagnostics();assert(d.parallax.time>4 and math.abs(d.parallax.offset)>0,'camera moves slowly')
 assert(not two.diagnostics().lighting.active,'inactive provider did not start lighting')
 local t=d.parallax.time;loader.events:emit('battle.ended',{});assert(three.diagnostics().parallax.time==0,'reset on battle end')
 local viewport=loader.hooks:call('render.viewport',function(c)return c end,{width=720,height=1280});assert(viewport.width>0 and viewport.height>0,'portrait viewport safe')
 assert(three.setBattleMode('native'));assert(not two.battleMode()and not three.battleMode(),'native mode keeps both loaded')
 assert(two.setBattleMode('2d'));assert(two.battleMode()==a)
 three.shutdown();two.shutdown();assert(#loader.errors==0,'no API callback errors');T.sdk.restoreRuntime();print('PASS presentation modes + camera '..game)
end
