function love.load()
  time=0
  cur=0
  timer=5;
  duration=0;
  lives=5
  kills=0
  idle=0
  reloadTime=2

  heart=love.graphics.newImage("sprites/heart.png")
  smallship=love.graphics.newImage("sprites/smallship.png")
  midship=love.graphics.newImage("sprites/midship.png")
  largeship=love.graphics.newImage("sprites/largeship.png")
  mothership=love.graphics.newImage("sprites/homeship.png")
  gun=love.graphics.newImage("sprites/gun.png")
  missile=love.graphics.newImage("sprites/bullet.png")
  bg=love.graphics.newImage("sprites/backgroundSpace_01.1.png")
  explosion=love.graphics.newImage("sprites/explosion_strip.png")

  mothership:setFilter("nearest", "nearest")
  gun:setFilter("nearest","nearest")
  heart:setFilter("nearest","nearest")
  smallship:setFilter("nearest","nearest")
  midship:setFilter("nearest","nearest")
  largeship:setFilter("nearest","nearest")
  missile:setFilter("nearest","nearest")
  bg:setFilter("nearest","nearest")
  explosion:setFilter("nearest","nearest")

  gunquad=love.graphics.newQuad(0,0,26,6,gun)
  missilequad=love.graphics.newQuad(0,0,24,14,missile)
  explode=love.graphics.newQuad(0,0,32,32,explosion)
  mothershipquad=love.graphics.newQuad(0,0,64,52,mothership)

  -- gunquad:setViewport(26,0,26,6)
  gunquad:setViewport(52,0,26,6)
  -- explosion:setViewport(0,0,32,32)

  flag=true
  counter=0
  width=800
  height=600
  title=love.graphics.newFont(24)
  normal=love.graphics.newFont(15)
  ships=0;
  ang=0
  ammo=5

  player={}
  aliens={}
  bullets={}
  explosions={}
  gunpoints={0,0.2,0.4,0.6,0.8,1}
  hitbox={{x=670,y=0,w=70,h=110},{x=700,y=110,w=80,h=350},{x=670,y=460,w=70,h=90},{x=0,y=0,w=0,h=0}}
end

function world()
  love.graphics.rectangle("fill",0,height-50,width,5)
  love.graphics.push()
  love.graphics.translate(0,height-50)
  love.graphics.setFont(title)
  love.graphics.print("Lives: ",0,5)
  for i=0, lives-1 do
    love.graphics.draw(heart,60+(30*i),5)
  end
  duration=time
  love.graphics.print("Time: " .. math.floor(duration*100)/100, 330, 5)
  love.graphics.print("Kills: ".. kills, width-150,5)
  love.graphics.pop()
  for i=1, 3 do
    love.graphics.rectangle("line",hitbox[i].x,hitbox[i].y,hitbox[i].w,hitbox[i].h)
  end
end


function draw_mothership()
  love.graphics.draw(mothership,mothershipquad,width-64*9,0,0,9,11)
  love.graphics.draw(gun,gunquad,width-2*10,25*11,math.rad(ang),10,11,26,3)
  -- love.graphics.line((width)-280*1,242,width,275)
end


function love.keypressed(key)
  if key=="space" then
    if ammo<1 then
      return
    end
    table.insert(bullets,{speed=400,hit=false,x=width-20-(260*math.cos(math.rad(ang))),y=(25*11-(260*math.sin(math.rad(ang)))),h=14*3,w=24*3,img=missile,an=ang,scale=3,an=ang})
    ammo=math.max(ammo-1,0)
    gunquad:setViewport(52+(5-ammo)*26,0,26,6)
    idle=0
  end
  if key == "escape" then
    love.event.quit()
  end
end


function reload()
  ammo=math.min(ammo+1,5)
  gunquad:setViewport(52+(5-ammo)*26,0,26,6)
  idle=0
end


function draw_ship()
  if (ships>5) then
    return
  end
  x=love.math.random(1,3)
  if cur<timer then
    -- cur=0
    return
  end
  cur=0;
  flag=false;
  counter=20
  if (ships==0) then
    flag=true
  end
  -- x=1
  if (x==1) then
    g=love.math.random(0,height-64-50)
    while not flag and counter>0 do
      flag=true
      for i=1,ships do
        if (g<aliens[i].y+aliens[i].h and g+64>aliens[i].y) then
          g=love.math.random(0,height-64-50)
          flag=false
        end;
      end
      counter=counter-1
    end
    if (not flag) then
      return
    end
    table.insert(aliens,{x=0,y=g,w=64,h=64,hx=12,hy=12,hw=52,hh=40,speed=60,health=1,form=1,img=smallship,scale=4})
    ships=ships+1
    return
  end
  if (x==2) then
    g=love.math.random(1,height-78-50)
    while not flag and counter>0 do
      flag= true
      for i=1,ships do
        if (g<aliens[i].y+aliens[i].h and g+78>aliens[i].y) then
          g=love.math.random(0,height-78-50)
          flag=false
        end;
      end
      counter = counter-1
    end
    if (not flag) then
      return
    end
    ships=ships+1
    table.insert(aliens,{x=0,y=g,w=84,h=78,hx=18,hy=9,hw=60,hh=60,speed=30,health=2,form=2,img=midship,scale=3})
    return
  end
  g=love.math.random(1,height-96-50)
  while not flag and counter>0 do
    flag=true
    for i=1,ships do
      if (g<aliens[i].y+aliens[i].h and g+96>aliens[i].y) then
        g=love.math.random(0,height-96-50)
        flag=false
      end
    end
    counter=counter-1
  end
  if (not flag) then
    return
  end
  ships=ships+1
  table.insert(aliens,{x=0,y=g,w=93,h=96,hx=63,hy=15,hw=33,hh=66,speed=20,health=3,form=3,img=largeship,scale=3})
end


function disappear()
  removal={}
  p=0
  for i=1,ships do
    if (aliens[i].health<=0) then
      table.insert(removal,i)
      table.insert(explosions,{x=aliens[i].x+aliens[i].w/2,y=aliens[i].y+aliens[i].h/2,t=0,frame=0})
      p=p+1
    end
  end
  for i=p,1 , -1 do
    table.remove(aliens,removal[i])
    ships=ships-1
  end
  removal={}
  for i=1,#bullets do
    if (bullets[i].hit==true) then
      table.insert(removal,i)
    end
  end
  for i=#removal,1 , -1 do
    table.remove(bullets,removal[i])
  end
end


function movemissile(missile,dt)
  missile.x=missile.x-(missile.speed*math.cos(math.rad(missile.an))) *dt
  missile.y=missile.y-(missile.speed*math.sin(math.rad(missile.an))) *dt
  -- missilequad:setViewport(24,0,48,14)
  -- missilequad:setViewport(0,0,24,14)
  if (missile.x<0 or missile.y>height or missile.y<0) then
    missile.hit=true
  end
end


function move(ship,dt)
  ship.x=ship.x+ship.speed * dt
  local bool=false
  for i=1,3 do
    if (ship.x+ship.w>hitbox[i].x and ship.x<hitbox[i].x+hitbox[i].w and ship.y+ship.h>hitbox[i].y and ship.y<hitbox[i].y+hitbox[i].h) then
      bool =true
    end
  end
  if (hitsgun(ship)) then
    ammo=0
    gunquad:setViewport(52+(5-ammo)*26,0,26,6)
    ship.health=0
    -- lives = lives-ship.form;
    return
  end
  if bool then
    ship.health=0
    lives=lives-ship.form
  end
end


function check()
  for i=1, #bullets do
    for j=1, ships do
      if (bullets[i].hit==false) then
        if ((bullets[i].x-bullets[i].w/2<aliens[j].x+aliens[j].w and bullets[i].x+bullets[i].w/2>aliens[j].x) and (bullets[i].y-bullets[i].h/2<aliens[j].y+aliens[j].h and bullets[i].y+bullets[i].h/2>aliens[j].y)) then
          bullets[i].hit=true
          aliens[j].health=aliens[j].health-1
          if (aliens[j].health<=0) then
            kills=kills+1
          end
        end
      end
    end
  end
end


function hitsgun(alien)
  a=math.rad(ang)
  for i=1,#gunpoints do
    px=780 -gunpoints[i]*260 *math.cos(a)
    py=275 - gunpoints[i]*260* math.sin(a)
    if px>alien.x and px <alien.x+alien.w and py> alien.y and py< alien.y+alien.h then
      return true
    end
  end
  return false
end


function love.update(dt)
  time=time+dt;
  idle=idle+dt
  if (idle>=reloadTime) then
    reload()
  end
  check()
  frame=math.floor(time*6)%2
  missilequad:setViewport(frame*24,0,24,14)
  if love.keyboard.isDown("left") then
    if ang-90 *dt>=-50 then
      ang=math.max(-50,ang-90 *dt)
    end
  end
  if love.keyboard.isDown("right") then
    if ang+90 *dt<=50 then
      ang=math.min(50,ang+ 90 *dt)
    end
  end
  for i=1,ships do
    move(aliens[i],dt)
  end
  for i=1, #bullets do
    movemissile(bullets[i],dt)
  end
  for i=1, #explosions do
    explosions[i].t=explosions[i].t+dt
  end
  disappear()
  cur=cur+dt
end

function love.draw()
  -- love.graphics.setBackgroundColor(1,1,1)
  love.graphics.draw(bg,0,0,0,1,1)
  draw_ship()
  for i=1, ships do
    love.graphics.draw(aliens[i].img,aliens[i].x,aliens[i].y,0,aliens[i].scale,aliens[i].scale)
    -- love.graphics.rectangle("line",aliens[i].x+aliens[i].hx,aliens[i].y+aliens[i].hy,aliens[i].hw, aliens[i].hh)
  end
  for i=1, #bullets do
    love.graphics.draw(bullets[i].img,missilequad,bullets[i].x,bullets[i].y,math.rad(bullets[i].an-180),bullets[i].scale,bullets[i].scale,12,7)
  end
  world()
  draw_mothership()
  removal={}
  for i=1, #explosions do
    frame=math.floor(explosions[i].t*16)
    explode:setViewport(frame*32,0,32,32)
    love.graphics.draw(explosion,explode,explosions[i].x,explosions[i].y,0,10,10,16,16)
    explosions[i].frame=explosions[i].frame+1
    if math.floor(explosions[i].t*16)>=8 then
      table.insert(removal,i)
    end
  end
  for i=#removal, 1, -1 do
    table.remove(explosions,removal[i])
  end
  love.graphics.push()
  love.graphics.translate(width-20,275)
  love.graphics.rotate(math.rad(ang))
  love.graphics.rectangle("line", -260, -33, 260, 66)
  love.graphics.pop()
end
