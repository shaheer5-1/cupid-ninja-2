function love.load()
  log={radius=100,ang=0,x=400,y=200}
  knife={x=0,y=250,w=10,h=100,b=false}
end

function love.update(dt)
  log.ang=log.ang+ 2 *dt
end

function draw_knife()
  love.graphics.rectangle("fill", knife.x, knife.y,knife.w,knife.h)
end

function love.draw()
  love.graphics.push()
  love.graphics.translate(log.x,log.y)
  draw_knife()
  love.graphics.rotate(log.ang)
  love.graphics.circle("fill",0,0,log.radius,60)
  love.graphics.setColor(1,0,0)
  love.graphics.circle("fill",10,10,50,60)
  love.graphics.setColor(1,1,1)
  love.graphics.pop()
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  end
end
