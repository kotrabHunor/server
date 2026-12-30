#define BLUR_FACTOR (0.00125f)
#define CRT_OVERSCAN (0.1f)
#define CRT_BEND (7.0f)

texture screenTexture;
sampler screenSampler = sampler_state
{
	Texture = (screenTexture);
	AddressU = Mirror;
	AddressV = Mirror;
};

float2 GetCrtCoords(float2 coord)
{
	// put in symmetrical coords
	coord = (coord - 0.5) * 2.0 / (CRT_OVERSCAN + 1.0);

	// scale it a bit
	coord *= 1.1;

	// deform coords
	coord.x *= 1.0 + pow(abs(coord.y) / CRT_BEND, 2.0);
	coord.y *= 1.0 + pow(abs(coord.x) / CRT_BEND, 2.0);

	// transform back to 0.0 - 1.0 space
	coord  = (coord / 2.0) + 0.5;

	return saturate(coord);
}

float4 PixelShaderFunction(float2 uv : TEXCOORD) : COLOR
{
	float4 sourceColor = tex2D(screenSampler, GetCrtCoords(uv));
	float4 bluredColor = sourceColor;

	for (float i = 1; i < 4; i++)
	{
		bluredColor += tex2D(screenSampler, GetCrtCoords(float2(uv.x, uv.y + (i * BLUR_FACTOR))));
		bluredColor += tex2D(screenSampler, GetCrtCoords(float2(uv.x, uv.y - (i * BLUR_FACTOR))));
		bluredColor += tex2D(screenSampler, GetCrtCoords(float2(uv.x - (i * BLUR_FACTOR), uv.y)));
		bluredColor += tex2D(screenSampler, GetCrtCoords(float2(uv.x + (i * BLUR_FACTOR), uv.y)));
	}

	bluredColor /= 9;

	float4 outputColor =
			(float4(0.00, 1.00, 0.65, 1.00) * bluredColor.r) +
			(float4(1.00, 0.80, 0.00, 1.00) * bluredColor.g) +
			(float4(1.00, 0.25, 0.00, 1.00) * bluredColor.b);

	outputColor +=
			float4(0.10, 0.90, 0.35, 1.00) * sourceColor.r * 0.75 +
			float4(0.65, 0.50, 0.00, 1.00) * sourceColor.g * 0.75 +
			float4(0.65, 0.12, 0.00, 1.00) * sourceColor.b * 0.75;

	// float4 outputColor = sourceColor + bluredColor;

	float blendRate = saturate(min(
		1 - abs(uv.x - 0.5) * 2,
		1 - abs(uv.y - 0.5) * 2
	) * 10);

	return saturate(outputColor) * blendRate;
}

technique Technique1
{
	pass Pass1
	{
		PixelShader = compile ps_2_a PixelShaderFunction();
	}
}
