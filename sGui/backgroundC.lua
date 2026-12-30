function renderBackground(el)
  local fadeAlpha = 1
  if guiElements[el].backgroundAlpha then
    fadeAlpha = guiElements[el].backgroundAlpha
  end
  if guiElements[el].fadeIn then
    local progress = getEasingValue(math.min(1, (now - guiElements[el].fadeIn) / guiElements[el].fadeInTime), "InOutQuad")
    fadeAlpha = fadeAlpha * progress
    guiElements[el].faded = false
    if 1 <= progress then
      guiElements[el].fadeIn = false
    end
  end
  if guiElements[el].fadeOut then
    local progress = 1 - getEasingValue(math.min(1, (now - guiElements[el].fadeOut) / guiElements[el].fadeOutTime), "InOutQuad")
    fadeAlpha = fadeAlpha * progress
    if progress <= 0 then
      guiElements[el].fadeOut = false
      guiElements[el].faded = true
    end
  end
  if not guiElements[el].faded and fadeAlpha > 0 then
    local x, y, sx, sy = guiElements[el].x, guiElements[el].y, guiElements[el].sx, guiElements[el].sy
    if guiElements[el].activateEffect and 0 < guiElements[el].activateEffect then
      sx = sx + math.max(5, sx * 0.05) * guiElements[el].activateEffect
      sy = sy + math.max(5, sy * 0.05) * guiElements[el].activateEffect
      x = x - math.max(5, sx * 0.05) * guiElements[el].activateEffect * 0.5
      y = y - math.max(5, sy * 0.05) * guiElements[el].activateEffect * 0.5
    end
    if guiElements[el].border then
      if fadeAlpha < 1 then
        dxDrawRectangle(x, y, sx, sy, bitReplace(guiElements[el].border, bitExtract(guiElements[el].border, 24, 8) * fadeAlpha, 24, 8))
      else
        dxDrawRectangle(x, y, sx, sy, guiElements[el].border)
      end
      x = x + guiElements[el].borderSize
      y = y + guiElements[el].borderSize
      sx = sx - guiElements[el].borderSize * 2
      sy = sy - guiElements[el].borderSize * 2
    end
    if guiElements[el].backgroundType == "solid" then
      if fadeAlpha < 1 then
        dxDrawRectangle(x, y, sx, sy, bitReplace(guiElements[el].background, bitExtract(guiElements[el].background, 24, 8) * fadeAlpha, 24, 8))
      else
        dxDrawRectangle(x, y, sx, sy, guiElements[el].background)
      end
    elseif guiElements[el].backgroundType == "gradient" then
      -- Add nil check for background field
      if guiElements[el].background then
        local tickValue = gradientTick[guiElements[el].background] or ""
        dxDrawImage(x, y, sx, sy, guiElements[el].background .. "." .. tickValue, 0, 0, 0, tocolor(255, 255, 255, fadeAlpha * 255))
      else
        -- Fallback to red rectangle if background is nil
        dxDrawRectangle(x, y, sx, sy, tocolor(255, 0, 0, fadeAlpha * 255))
      end
    else
      dxDrawRectangle(x, y, sx, sy, tocolor(255, 0, 0, fadeAlpha * 255))
    end
    if guiElements[el].hoverAlpha and 0 < guiElements[el].hoverAlpha and guiElements[el].hoverType ~= "none" then
      if guiElements[el].hoverType == "solid" then
        if fadeAlpha < 1 then
          dxDrawRectangle(x, y, sx, sy, bitReplace(guiElements[el].hover, bitExtract(guiElements[el].hover, 24, 8) / 255 * guiElements[el].hoverAlpha * fadeAlpha, 24, 8))
        else
          dxDrawRectangle(x, y, sx, sy, guiElements[el].hover)
        end
      elseif guiElements[el].hoverType == "gradient" then
        -- Add nil check for hover field
        if guiElements[el].hover then
          local hoverTickValue = gradientTick[guiElements[el].hover] or ""
          dxDrawImage(x, y, sx, sy, guiElements[el].hover .. "." .. hoverTickValue, 0, 0, 0, tocolor(255, 255, 255, guiElements[el].hoverAlpha * fadeAlpha))
        else
          -- Fallback to green rectangle if hover is nil
          dxDrawRectangle(x, y, sx, sy, tocolor(0, 255, 0, guiElements[el].hoverAlpha * fadeAlpha))
        end
      else
        dxDrawRectangle(x, y, sx, sy, tocolor(0, 255, 0, guiElements[el].hoverAlpha * fadeAlpha))
      end
    end
  end
end
function setGuiBackgroundAlpha(el, alpha)
  if tonumber(el) and guiElements[el] then
    guiElements[el].backgroundAlpha = alpha
  else
    throwGuiError("setGuiBackgroundAlpha: invalid guiElement (" .. tostring(el) .. ")")
  end
end
function setGuiBackgroundBorder(el, size, color)
  if tonumber(el) and guiElements[el] then
    if tonumber(size) then
      guiElements[el].borderSize = size
      setElementColorToData(el, "border", color)
    else
      guiElements[el].border = nil
    end
  else
    throwGuiError("setGuiBackgroundBorder: invalid guiElement (" .. tostring(el) .. ")")
  end
end
