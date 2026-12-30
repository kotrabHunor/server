::IncludeLights::

float3 gCameraPosition : CAMERAPOSITION;
float4x4 gWorld : WORLD;
float4x4 gWorldViewProjection : WORLDVIEWPROJECTION;

#if CONVEYOR_BELT
	float ConveyorBeltScroll = 0.f;
#endif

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
	#if CONVEYOR_BELT
		float4 inputColor = tex2D(gSampler0, float2(PS.TexCoord.x, PS.TexCoord.y + ConveyorBeltScroll));
	#else
		float4 inputColor = tex2D(gSampler0, PS.TexCoord);
	#endif

	float3 outputColor = float3(0, 0, 0);

	::ApplyPerPixelLighting::
	::ApplyPerPixelFog::

	return float4(outputColor, inputColor.a);
}

/* -------------------------------------------------------------------------- */

technique ObjectLighting
{
	pass Pass1
	{
		VertexShader = compile vs_3_0 VertexShaderFunction();
		PixelShader = compile ps_3_0 PixelShaderFunction();
	}
}