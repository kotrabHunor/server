::IncludeLights::

float3 gCameraPosition : CAMERAPOSITION;
float4x4 gWorld : WORLD;
float4x4 gWorldViewProjection : WORLDVIEWPROJECTION;

/* -------------------------------------------------------------------------- */

texture OreTexture;
sampler OreSampler = sampler_state
{
	Texture = (OreTexture);
};

#if METALLIC_ORE
	texture GlitterTexture;
	sampler GlitterSampler = sampler_state
	{
		Texture = (GlitterTexture);
	};

	texture NoiseTexture;
	sampler NoiseSampler = sampler_state
	{
		Texture = (NoiseTexture);
		AddressU = Wrap;
		AddressV = Wrap;
	};
#endif

/* -------------------------------------------------------------------------- */

struct VSInput
{
	float3 Position : POSITION0;
	float2 TexCoord : TEXCOORD0;
	float3 Normal : NORMAL0;
};

struct PSInput
{
	float4 Position : POSITION0;
	float2 TexCoord : TEXCOORD0;
	float3 WorldPosition : TEXCOORD1;
	float3 WorldNormal : TEXCOORD2;
};

/* -------------------------------------------------------------------------- */

PSInput VertexShaderFunction(VSInput VS)
{
	PSInput PS = (PSInput)0;

	PS.Position = mul(float4(VS.Position, 1), gWorldViewProjection);
	PS.TexCoord = VS.TexCoord;

	PS.WorldPosition = mul(float4(VS.Position, 1), gWorld).xyz;
	PS.WorldNormal = mul(VS.Normal, (float3x3)gWorld);

	return PS;
}

float4 PixelShaderFunction(PSInput PS) : COLOR0
{
	float4 inputColor = tex2D(OreSampler, PS.TexCoord);
	float3 outputColor = float3(0, 0, 0);

	::ApplyPerPixelLighting::

	#if METALLIC_ORE
		float3 viewDirection = normalize(PS.WorldPosition - gCameraPosition);

		float glitScalar = tex2D(GlitterSampler, PS.TexCoord).r;
		float3 noiseValue = tex2D(NoiseSampler, PS.TexCoord * 3).rgb - 0.5;
		float noiseStrength = pow(dot(normalize(noiseValue), viewDirection), 50.0) * 5.0;

		outputColor = outputColor * (1 - pow(glitScalar, 0.5) * 0.5) * (1 + pow(glitScalar, 1.5) * noiseStrength);
	#endif

	::ApplyPerPixelFog::

	return float4(outputColor, inputColor.a);
}

/* -------------------------------------------------------------------------- */

technique OreLighting
{
	pass Pass1
	{
		VertexShader = compile vs_3_0 VertexShaderFunction();
		PixelShader = compile ps_3_0 PixelShaderFunction();
	}
}