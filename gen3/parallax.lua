-- 2.5D projection: textured depth strips + independent sprite/detail planes.
-- No pixel processing, no global graphics replacement, no gameplay movement.
return function(R)
 local P={time=0,meshes=setmetatable({},{__mode='k'}),failed=false}
 function P.enabled()return R.active()and R.option('parallax',true)~=false end
 function P.update(dt)
  if not P.enabled()or not(R.lighting and R.lighting.active)then return end
  dt=tonumber(dt)or 0;if dt~=dt then return end
  P.time=(P.time+math.max(0,math.min(dt,.1)))%36000
 end
 function P.reset()P.time=0 end
 function P.wave()
  local period=math.max(12,tonumber(R.option('parallax_period',32))or 32)
  return math.sin(P.time*math.pi*2/period)
 end
 function P.offset(depth,width)
  if not P.enabled()then return 0 end
  local amplitude=math.max(0,math.min(5,tonumber(R.option('parallax_strength',3))or 3))
  return -P.wave()*amplitude*(width or 240)/240*(depth or 1)
 end
 function P.depth(side)
  return (side=='player'or type(side)=='number'and side%2==0)and 1 or .62
 end
 function P.spriteOffset(side,plan)return P.offset(P.depth(side),240)/(plan and plan.k or 1),0 end
 function P.layerOffset(layer,w)
  return P.offset(layer=='front'and 1.35 or layer=='animated'and .65 or .42,w)
 end
 function P.drawBackdrop(img,x,y,scale,width)
  local g=love.graphics
  local function normal()
   if R.lighting then return R.lighting.sceneryBackground(g.draw,img,x,y,0,scale,scale)end
   return g.draw(img,x,y,0,scale,scale)
  end
  if not P.enabled()or P.failed or not g.newMesh then return normal()end
  local iw,ih=img:getDimensions()
  local vertices={}
  -- 25 depth rows, only 50 vertices. Pixel art textures remain unchanged.
  for row=0,24 do
   local v=row/24
   local depth=v<.50 and .12+v*.36 or .30+(v-.50)*1.4
   local dx=P.offset(depth,width)/scale
   vertices[#vertices+1]={dx,v*ih,0,v,1,1,1,1}
   vertices[#vertices+1]={iw+dx,v*ih,1,v,1,1,1,1}
  end
  local ok,err=pcall(function()
   local mesh=P.meshes[img]
   if not mesh then mesh=g.newMesh(vertices,'strip','stream');mesh:setTexture(img);P.meshes[img]=mesh
   else mesh:setVertices(vertices)end
   local function draw(_,...)return g.draw(mesh,...)end
   if R.lighting then R.lighting.sceneryBackground(draw,img,x,y,0,scale,scale)else draw(img,x,y,0,scale,scale)end
  end)
  if not ok then P.failed=true;R.warn('parallax GPU fallback',err);return normal()end
 end
 function P.shutdown()
  for _,mesh in pairs(P.meshes)do if mesh.release then mesh:release()end end
  P.meshes=setmetatable({},{__mode='k'});P.reset()
 end
 return P
end
