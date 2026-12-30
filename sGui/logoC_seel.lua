local sightlangStatImgHand = false
local sightlangStaticImage = {}
local sightlangStaticImageToc = {}
local sightlangStaticImageUsed = {}
local sightlangStaticImageDel = {}
local processsightlangStaticImage = {}
sightlangStaticImageToc[0] = true
local sightlangStatImgPre
function sightlangStatImgPre()
  local now = getTickCount()
  if sightlangStaticImageUsed[0] then
    sightlangStaticImageUsed[0] = false
    sightlangStaticImageDel[0] = false
  elseif sightlangStaticImage[0] then
    if sightlangStaticImageDel[0] then
      if now >= sightlangStaticImageDel[0] then
        if isElement(sightlangStaticImage[0]) then
          destroyElement(sightlangStaticImage[0])
        end
        sightlangStaticImage[0] = nil
        sightlangStaticImageDel[0] = false
        sightlangStaticImageToc[0] = true
        return
      end
    else
      sightlangStaticImageDel[0] = now + 5000
    end
  else
    sightlangStaticImageToc[0] = true
  end
  if sightlangStaticImageToc[0] then
    sightlangStatImgHand = false
    removeEventHandler("onClientPreRender", getRootElement(), sightlangStatImgPre)
  end
end
processsightlangStaticImage[0] = function()
  if not isElement(sightlangStaticImage[0]) then
    sightlangStaticImageToc[0] = false
    sightlangStaticImage[0] = dxCreateTexture("logo/4.dds", "argb", true)
  end
  if not sightlangStatImgHand then
    sightlangStatImgHand = true
    addEventHandler("onClientPreRender", getRootElement(), sightlangStatImgPre, true, "high+999999999")
  end
end
local sightlangDynImgHand = false
local sightlangDynImgLatCr = falselocal
sightlangDynImage = {}
local sightlangDynImageForm = {}
local sightlangDynImageMip = {}
local sightlangDynImageUsed = {}
local sightlangDynImageDel = {}
local sightlangDynImgPre
function sightlangDynImgPre()
  local now = getTickCount()
  sightlangDynImgLatCr = true
  local rem = true
  for k in pairs(sightlangDynImage) do
    rem = false
    if sightlangDynImageDel[k] then
      if now >= sightlangDynImageDel[k] then
        if isElement(sightlangDynImage[k]) then
          destroyElement(sightlangDynImage[k])
        end
        sightlangDynImage[k] = nil
        sightlangDynImageForm[k] = nil
        sightlangDynImageMip[k] = nil
        sightlangDynImageDel[k] = nil
        break
      end
    elseif not sightlangDynImageUsed[k] then
      sightlangDynImageDel[k] = now + 5000
    end
  end
  for k in pairs(sightlangDynImageUsed) do
    if not sightlangDynImage[k] and sightlangDynImgLatCr then
      sightlangDynImgLatCr = false
      sightlangDynImage[k] = dxCreateTexture(k, sightlangDynImageForm[k], sightlangDynImageMip[k])
    end
    sightlangDynImageUsed[k] = nil
    sightlangDynImageDel[k] = nil
    rem = false
  end
  if rem then
    removeEventHandler("onClientPreRender", getRootElement(), sightlangDynImgPre)
    sightlangDynImgHand = false
  end
end
local function dynamicImage(img, form, mip)
  if not sightlangDynImgHand then
    sightlangDynImgHand = true
    addEventHandler("onClientPreRender", getRootElement(), sightlangDynImgPre, true, "high+999999999")
  end
  if not sightlangDynImage[img] then
    sightlangDynImage[img] = dxCreateTexture(img, form, mip)
  end
  sightlangDynImageForm[img] = form
  sightlangDynImageUsed[img] = true
  return sightlangDynImage[img]
end
function playLogoAnimation(el, animType, animationTime)
  if tonumber(el) and guiElements[el] then
    if guiElements[el].type == "logo" then
      guiElements[el].logoAnimationType = animType
      if animType == "in" then
        guiElements[el].logoAnimations = {
          {
            now + animationTime * 0,
            animationTime
          },
          {
            now + animationTime * 1,
            animationTime
          },
          {
            now + animationTime * 2,
            animationTime
          },
          {
            now + animationTime * 3,
            animationTime
          },
          {
            now + animationTime * 4,
            animationTime * 3
          }
        }
      elseif animType == "out" then
        guiElements[el].logoAnimations = {
          {now, animationTime},
          {now, animationTime},
          {now, animationTime},
          {now, animationTime},
          {
            now,
            animationTime * 2
          }
        }
      elseif animType == "in-inv" then
        guiElements[el].logoAnimations = {
          {
            now + animationTime * 4,
            animationTime
          },
          {
            now + animationTime * 3,
            animationTime
          },
          {
            now + animationTime * 2,
            animationTime
          },
          {
            now + animationTime * 1,
            animationTime
          },
          {
            now + animationTime * 0,
            animationTime
          }
        }
      elseif animType == "hexa" then
        guiElements[el].logoAnimations = {
          {
            now + animationTime * 0,
            animationTime
          },
          false,
          false,
          false,
          false
        }
      elseif animType == "hexa2" then
        guiElements[el].logoAnimations = {
          {now, 0},
          {
            now + animationTime * 0,
            animationTime
          },
          {
            now + animationTime * 1,
            animationTime
          },
          {
            now + animationTime * 2,
            animationTime
          },
          {
            now + animationTime * 3,
            animationTime * 3
          }
        }
      end
    else
      throwGuiError("playLogoAnimation: guiElement it not logo")
    end
  else
    throwGuiError("playLogoAnimation: invalid guiElement")
  end
end
function setLogoAnimated(el, animated)
  if tonumber(el) and guiElements[el] then
    if guiElements[el].type == "logo" then
      guiElements[el].animatedLogo = animated
    else
      throwGuiError("setLogoAnimated: guiElement it not logo")
    end
  else
    throwGuiError("setLogoAnimated: invalid guiElement")
  end
end
function renderFunctions.logo(el)
  local fadeAlpha = 1
  if guiElements[el].fadeIn then
    local progress = getEasingValue(math.min(1, (now - guiElements[el].fadeIn) / guiElements[el].fadeInTime), "InOutQuad")
    fadeAlpha = progress
    guiElements[el].faded = false
    if 1 <= progress then
      guiElements[el].fadeIn = false
    end
  end
  if guiElements[el].fadeOut then
    local progress = 1 - getEasingValue(math.min(1, (now - guiElements[el].fadeOut) / guiElements[el].fadeOutTime), "InOutQuad")
    fadeAlpha = progress
    if progress <= 0 then
      guiElements[el].fadeOut = false
      guiElements[el].faded = true
    end
  end
  if guiElements[el].animatedLogo then
    if guiElements[el].logoAnimations then
      for k = 1, 5 do
        if guiElements[el].logoAnimations[k] then
          local progress = 1
          if 0 < guiElements[el].logoAnimations[k][2] then
            progress = math.min(math.max((now - guiElements[el].logoAnimations[k][1]) / guiElements[el].logoAnimations[k][2], 0), 1)
          end
          local alpha = 0
          local scale = 1.2
          if guiElements[el].logoAnimationType == "in" or guiElements[el].logoAnimationType == "hexa" or guiElements[el].logoAnimationType == "hexa2" then
            alpha, scale = interpolateBetween(0, 1.2, 0, 255, 1, 0, progress, "OutQuad")
          elseif guiElements[el].logoAnimationType == "out" or guiElements[el].logoAnimationType == "in-inv" then
            alpha, scale = interpolateBetween(255, 1, 0, 0, 1.2, 0, progress, "OutQuad")
          end
          dxDrawImage(guiElements[el].x - guiElements[el].sx / 2 * scale, guiElements[el].y - guiElements[el].sy / 2 * scale, guiElements[el].sx * scale, guiElements[el].sy * scale, dynamicImage("logo/" .. k - 1 .. ".dds"), 0, 0, 0, tocolor(255, 255, 255, alpha * fadeAlpha))
        end
      end
    end
  else
    sightlangStaticImageUsed[0] = true
    if sightlangStaticImageToc[0] then
      processsightlangStaticImage[0]()
    end
    dxDrawImage(guiElements[el].x - guiElements[el].sx / 2, guiElements[el].y - guiElements[el].sy / 2, guiElements[el].sx, guiElements[el].sy, sightlangStaticImage[0], 0, 0, 0, tocolor(255, 255, 255, 255 * fadeAlpha))
  end
end
