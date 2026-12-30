::IncludeLights::

float MeltProgress;
float3 MetalColor;

float3 gCameraPosition : CAMERAPOSITION;
float4x4 gWorld : WORLD;
float4x4 gWorldViewProjection : WORLDVIEWPROJECTION;

/* -------------------------------------------------------------------------- */

texture gTexture0 < string textureState="0,Texture"; >;
sampler gSampler0 = sampler_state { Texture = (gTexture0); };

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
	float4 inputColor = tex2D(gSampler0, PS.TexCoord);
	float3 outputColor = float3(0, 0, 0);
	float3 meltingColor = MetalColor;

	if (MeltProgress >= MeltStep3)
	{
		float stepProgress = (MeltProgress - MeltStep3) / (1 - MeltStep3);
		float3 stepColor = lerp(MeltColor2, MeltColor3, stepProgress);

		meltingColor *= stepColor * lerp(0.45, 0.00, stepProgress);
		meltingColor += stepColor * lerp(0.50, 0.75, stepProgress);
	}
	else if (MeltProgress >= MeltStep2)
	{
		float stepProgress = (MeltProgress - MeltStep2) / (MeltStep3 - MeltStep2);
		float3 stepColor = lerp(MeltColor1, MeltColor2, stepProgress);

		meltingColor *= stepColor * lerp(0.75, 0.45, stepProgress);
		meltingColor += stepColor * lerp(0.20, 0.50, stepProgress);
	}
	else if (MeltProgress >= MeltStep1)
	{
		float stepProgress = (MeltProgress - MeltStep1) / (MeltStep2 - MeltStep1);
		float3 stepColor = lerp(MeltColor3, MeltColor1, stepProgress);

		meltingColor *= stepColor * lerp(1.00, 0.75, stepProgress);
		meltingColor += stepColor * lerp(0.00, 0.20, stepProgress);
	}
	
	inputColor.rgb *= meltingColor;

	::ApplyPerPixelLighting::
	::ApplyPerPixelFog::

	return float4(outputColor, inputColor.a);
}

/* -------------------------------------------------------------------------- */

technique MetalMelting
{
	pass Pass1
	{
		VertexShader = compile vs_3_0 VertexShaderFunction();
		PixelShader = compile ps_3_0 PixelShaderFunction();
	}
}