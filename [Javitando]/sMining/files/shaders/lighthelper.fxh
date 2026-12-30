>export:IncludeLights

	::loop(i, 1, ::maxSpotLights::)
	float3 SpotLightPos(:i:);
	float3 SpotLightDir(:i:);
	bool SpotLightState(:i:) = false;
	::end
	
	::loop(i, 1, ::maxPointLights::)
	float3 PointLightPos(:i:);
	bool PointLightState(:i:) = false;
	::end

	::loop(i, 1, ::maxRedLights::)
	float3 RedLightPos(:i:);
	float3 RedLightDir(:i:);
	bool RedLightState(:i:) = false;
	::end

	::loop(i, 1, ::maxOrangeLights::)
	float3 OrangeLightPos(:i:);
	float2 OrangeLightData(:i:);
	float OrangeLightProgress(:i:) = -1;
	bool OrangeLightState(:i:) = false;
	::end

	/* -------------------------------------------------------------------------- */

	static const float3 SpotLightDiffuse = float3(1, 0.95, 0.75) * 1.15;
	static const float3 SmallSpotDiffuse = float3(1, 0.95, 0.75) * 2.00;

	float3 CalculateSpotLight(float3 diffuseColor, float3 lightPosition, float3 lightDirection, float3 worldPosition, float3 worldNormal)
	{
		float3 finalColor = 0;
		float3 toPixelVec = lightPosition - worldPosition;

		float lightDistance = length(toPixelVec);
		if (lightDistance > 20)
			return finalColor;
		
		if (lightDistance > 0)
			toPixelVec /= lightDistance;

		if (dot(toPixelVec, worldNormal) > 0.0f)
		{
			finalColor += diffuseColor * SpotLightDiffuse;
			finalColor /= (0.8 + lightDistance * 0.0225) + (0.125 * lightDistance * lightDistance);
			finalColor *= pow(max(dot(-toPixelVec, lightDirection), 0.0f), 5.5);
		}

		return finalColor + max(0, 1 - distance(lightPosition, worldPosition) / 0.025) * diffuseColor * SmallSpotDiffuse;
	}

	/* -------------------------------------------------------------------------- */

	float3 PointDiffuse = float3(0.96, 0.88, 0.55) * 0.5;
	float PointSurge = 1;

	static const float3 SmallPointDiffuse = float3(0.96, 0.88, 0.55) * 2;
	static const float3 PointBulbOffset = float3(0, 0, 2);

	float3 CalculatePointLight(float3 diffuseColor, float3 lightPosition, float3 worldPosition)
	{
		float3 bulbPosition = lightPosition + PointBulbOffset;
		
		float3 groundDistVector = worldPosition - lightPosition;
		float3 ceilingDistVector = worldPosition - bulbPosition;

		float groundDistSq = dot(groundDistVector, groundDistVector);
		float ceilingDistSq = dot(ceilingDistVector, ceilingDistVector);

		float groundAttenuation = pow(saturate(1 - groundDistSq / 64), 4); // Squared! 64 : 8*8 | 4 : 2*2
		float ceilingAttenuation = saturate(1 - ceilingDistSq / 0.04); // Squared! 0.04 : 0.2*0.2

		return (groundAttenuation * diffuseColor * PointDiffuse + ceilingAttenuation * diffuseColor * SmallPointDiffuse) * PointSurge;
	}

	/* -------------------------------------------------------------------------- */

	static const float3 RedLightDiffuse = float3(1, 0.1, 0.1) * 0.75;
	static const float3 RedPointDiffuse = float3(1, 0.1, 0.1) * 2.00;

	float3 CalculateRedSpotLight(float3 diffuseColor, float3 lightPosition, float3 lightDirection, float3 worldPosition, float3 worldNormal)
	{
		float3 finalColor = 0;

		float3 lightToPixelVec = lightPosition - worldPosition;
		float  lightDistanceSq = dot(lightToPixelVec, lightToPixelVec);

		static const float maxDistanceSq = 15 * 15;

		if (lightDistanceSq > maxDistanceSq)
			return finalColor;

		float lightDistance = sqrt(lightDistanceSq);

		if (lightDistance > 0)
			lightToPixelVec /= lightDistance;
	
		if (dot(lightToPixelVec, worldNormal) > 0.0f)
		{
			finalColor += diffuseColor * RedLightDiffuse;
			finalColor /= (0.75 + lightDistance * 0.02) + (lightDistanceSq * 0.1);
			finalColor *= pow(saturate(dot(-lightToPixelVec, lightDirection)), 3.5);
		}

		return finalColor + saturate(1 - lightDistance / 0.1) * diffuseColor * RedPointDiffuse;
	}

	/* -------------------------------------------------------------------------- */

	static const float3 MeltColor1 = {1, 0.25, 0.25};
	static const float3 MeltColor2 = {0.8, 0.5, 0.1};
	static const float3 MeltColor3 = {1, 0.95, 0.85};

	static const float MeltStep1 = 0;
	static const float MeltStep2 = 0.75 / 2;
	static const float MeltStep3 = 0.75;

	float3 CalculateOrangeSpotLight(float3 diffuseColor, float3 lightPosition, float3 worldPosition, float2 lightData, float lightProgress)
	{
		#define LIGHT_RADIUS (lightData.x)
		#define LIGHT_BRIGHTNESS (lightData.y)

		if (LIGHT_RADIUS > 0)
		{
			float3 lightColor = {0.96, 0.5, 0.05}; // Detonation color

			if (lightProgress >= 0)
			{
				if (lightProgress >= 0.5)
				{
					float colorProgress = (lightProgress - 0.5) / 0.5;
					float3 colorMix = lerp(MeltColor1, MeltColor2, colorProgress);

					lightColor *= colorMix * lerp(0.75, 0.45, colorProgress);
					lightColor += colorMix * lerp(0.20, 0.50, colorProgress);
				}
				else if (lightProgress >= MeltStep1)
				{
					float colorProgress = (lightProgress - MeltStep1) / (0.5 - MeltStep1);
					float3 colorMix = lerp(MeltColor3, MeltColor1, colorProgress);

					lightColor *= colorMix * lerp(1, 0.75, colorProgress);
					lightColor += colorMix * lerp(0, 0.20, colorProgress);
				}
			}

			return pow(max(0, 1 - distance(worldPosition, lightPosition) / LIGHT_RADIUS), 2) * diffuseColor * lightColor * LIGHT_BRIGHTNESS;
		}

		return diffuseColor;
	}

<exportend

>export:ApplyPerPixelLighting
	::loop(i, 1, ::maxSpotLights::)
		if (SpotLightState(:i:)) outputColor += CalculateSpotLight(inputColor.rgb, SpotLightPos(:i:), SpotLightDir(:i:), PS.WorldPosition, PS.WorldNormal);
	::end

	::loop(i, 1, ::maxPointLights::)
		if (PointLightState(:i:)) outputColor += CalculatePointLight(inputColor.rgb, PointLightPos(:i:), PS.WorldPosition);
	::end

	::loop(i, 1, ::maxRedLights::)
		if (RedLightState(:i:)) outputColor += CalculateRedSpotLight(inputColor.rgb, RedLightPos(:i:), RedLightDir(:i:), PS.WorldPosition, PS.WorldNormal);
	::end

	::loop(i, 1, ::maxOrangeLights::)
		if (OrangeLightState(:i:)) outputColor += CalculateOrangeSpotLight(inputColor.rgb, OrangeLightPos(:i:), PS.WorldPosition, OrangeLightData(:i:), OrangeLightProgress(:i:));
	::end
<exportend

>export:ApplyPerPixelFog
	outputColor *= min(1, (::insideFarClipDistance:: - distance(gCameraPosition, PS.WorldPosition)) / 15);
<exportend