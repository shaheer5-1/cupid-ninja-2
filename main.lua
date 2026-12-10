function love.load()
  time=os.clock()
  cur=0
  timer=5;
  duration=0;
  lives=5
  kills=0
  heart=love.graphics.newImage("sprites/heart.png")
  smallship=love.graphics.newImage("sprites/smallship.png")
  midship=love.graphics.newImage("sprites/midship.png")
  largeship=love.graphics.newImage("sprites/largeship.png")
  player={}
  aliens={}
  flag=true
  counter=0
  -- small={x=0,y=0,w=40,h=15,speed=60}
  -- mid={x=100,y=100,w=80,h=30,speed=40}
  -- large={x=200,y=200,w=160,h=50,speed = 30}
  width=800
  height=600
  title=love.graphics.newFont(24)
  normal=love.graphics.newFont(15)
  ships=0;
  print(midship:getHeight())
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
  duration=os.clock()-time
  love.graphics.print("Time: " .. duration, 330, 5)
  love.graphics.print("Kills: ".. kills, width-150,5)
  love.graphics.pop()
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
      end;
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
    if (aliens[i].health==0) then
      table.insert(removal,i)
      p=p+1
    end
  end
  for i=p,1 , -1 do
    table.remove(aliens,removal[i])
    ships=ships-1
  end
end


function move(ship,dt)
  ship.x=ship.x+ship.speed * dt
  if (ship.x+ship.w>width) then
    ship.health=0
    lives = lives-ship.form;
  end
end


function love.update(dt)
  for i=1,ships do
    move(aliens[i],dt)
  end
  disappear()
  cur=cur+dt
end


function love.draw()
  draw_ship()
  for i=1, ships do
    love.graphics.draw(aliens[i].img,aliens[i].x,aliens[i].y,0,aliens[i].scale,aliens[i].scale)
    love.graphics.rectangle("line",aliens[i].x+aliens[i].hx,aliens[i].y+aliens[i].hy,aliens[i].hw, aliens[i].hh)
  end
  world()
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end
