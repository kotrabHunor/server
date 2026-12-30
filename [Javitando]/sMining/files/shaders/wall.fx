::IncludeLights::

float3 BasePos;
float BaseCos;
float BaseSin;

float4x4 gWorldViewProjection : WORLDVIEWPROJECTION;
float3 gCameraPosition : CAMERAPOSITION;

/* -------------------------------------------------------------------------- */

texture DirtTexture;
sampler DirtSampler = sampler_state { Texture = (DirtTexture); };

texture DepthTexture;
sampler DepthSampler = sampler_state { Texture = (DepthTexture); };

texture NormalTexture;
sampler NormalSampler = sampler_state { Texture = (NormalTexture); };

/* -------------------------------------------------------------------------- */

struct VSInput
{
	float3 Position : POSITION0;
	float2 TexCoord : TEXCOORD0;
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

	return PS;
}

float4 PixelShaderFunction(PSInput PS) : COLOR0
{
	float4 inputColor = tex2D(DirtSampler, PS.TexCoord);
	float depthSample = tex2D(DepthSampler, -PS.TexCoord).r;
	float3 normalSample = tex2D(NormalSampler, -PS.TexCoord).rgb;

	PS.WorldNormal = normalize(float3( // decode normal from texture
		normalSample.r * 2 - 1,
		normalSample.g * 2 - 1,
		normalSample.b * 2 - 1
	));

	PS.WorldPosition = float3(
		BasePos.x - PS.TexCoord.x * ::wallMeshWidth:: * BaseCos - depthSample * ::wallMaximumDepth:: * BaseSin,
		BasePos.y - PS.TexCoord.x * ::wallMeshWidth:: * BaseSin + depthSample * ::wallMaximumDepth:: * BaseCos,
		BasePos.z - PS.TexCoord.y * ::wallMeshHeight::
	);

	float3 outputColor = float3(0, 0, 0);
	float darkenFactor = abs(dot(PS.WorldNormal, float3(-BaseSin, BaseCos, 0)));

	::ApplyPerPixelLighting::
	::ApplyPerPixelFog::

	return float4(outputColor * darkenFactor, 1);
}

/* -------------------------------------------------------------------------- */

technique WallLighting
{
	pass Pass1
	{
		VertexShader = compile vs_3_0 VertexShaderFunction();
		PixelShader = compile ps_3_0 PixelShaderFunction();
	}
}