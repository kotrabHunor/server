#if INSIDE_MINE
	::IncludeLights::
#endif

float3 gCameraPosition : CAMERAPOSITION;
float4x4 gWorld : WORLD;
float4x4 gWorldViewProjection : WORLDVIEWPROJECTION;

#define M_PI (3.14159265358f)

/* -------------------------------------------------------------------------- */

#if INSIDE_MINE
	texture DiffuseTexture < string textureState="0,Texture"; >;
	sampler DiffuseSampler = sampler_state
	{
		Texture = (DiffuseTexture);
	};
#endif

texture DirtMapTexture;
sampler DirtMapSampler = sampler_state
{
	Texture = (DirtMapTexture);
};

/* -------------------------------------------------------------------------- */

struct VSInput
{
	float3 Position : POSITION0;
	float2 TexCoord : TEXCOORD0;
	float3 Normal : NORMAL0;
#if !INSIDE_MINE
	float4 Diffuse : COLOR0;
#endif
};

struct PSInput
{
	float4 Position : POSITION0;
	float2 TexCoord : TEXCOORD0;
#if INSIDE_MINE
	float3 WorldPosition : TEXCOORD1;
	float3 WorldNormal : TEXCOORD2;
	float1 Rotation : TEXCOORD3;
#else
	float1 Rotation : TEXCOORD1;
	float4 Diffuse : COLOR0;
#endif
};

/* -------------------------------------------------------------------------- */

#if !INSIDE_MINE
	int gLighting < string renderState="LIGHTING"; >;
	float4 gGlobalAmbient < string renderState="AMBIENT"; >;

	int gDiffuseMaterialSource < string renderState="DIFFUSEMATERIALSOURCE"; >;
	int gAmbientMaterialSource < string renderState="AMBIENTMATERIALSOURCE"; >;
	int gEmissiveMaterialSource < string renderState="EMISSIVEMATERIALSOURCE"; >;

	float4 gMaterialAmbient < string materialState="Ambient"; >;
	float4 gMaterialDiffuse < string materialState="Diffuse"; >;
	float4 gMaterialEmissive < string materialState="Emissive"; >;
	
	float4 MTACalcGTABuildingDiffuse(float4 InDiffuse)
	{
		float4 OutDiffuse;

		if (!gLighting)
		{
			OutDiffuse = InDiffuse;
		}
		else
		{
			float4 ambient = gAmbientMaterialSource == 0 ? gMaterialAmbient : InDiffuse;
			float4 diffuse = gDiffuseMaterialSource == 0 ? gMaterialDiffuse : InDiffuse;
			float4 emissive = gEmissiveMaterialSource == 0 ? gMaterialEmissive : InDiffuse;
			
			OutDiffuse = gGlobalAmbient * saturate(ambient + emissive);
			OutDiffuse.a *= diffuse.a;
		}

		return OutDiffuse;
	}
#endif

PSInput VertexShaderFunction(VSInput VS)
{
	PSInput PS = (PSInput)0;

	if (!all(VS.Normal))
	{
		VS.Normal = float3(0, 0, 1);
	}

#if !INSIDE_MINE
	VS.Position += VS.Normal * 0.001;
#endif

	PS.Position = mul(float4(VS.Position, 1), gWorldViewProjection);
	PS.TexCoord = VS.TexCoord;

#if INSIDE_MINE
	PS.WorldPosition = mul(float4(VS.Position, 1), gWorld).xyz;
	PS.WorldNormal = mul(VS.Normal, (float3x3)gWorld);
#else
	PS.Diffuse = MTACalcGTABuildingDiffuse(VS.Diffuse);
#endif

	PS.Rotation = atan2(VS.Normal.y, VS.Normal.x);

	return PS;
}

float4 PixelShaderFunction(PSInput PS) : COLOR0
{
	float mapSample = tex2D(DirtMapSampler, PS.TexCoord * 2.f).r;
	float maskValue = 1 - abs(PS.Rotation - M_PI * 0.5f) / M_PI;
	float4 dirtColor = float4(0.12549019607843137, 0.10980392156862746, 0.06901960784313725, mapSample * maskValue);

#if INSIDE_MINE
	float4 inputColor = tex2D(DiffuseSampler, PS.TexCoord);
	float3 outputColor = float3(0, 0, 0);

	inputColor.rgb = (dirtColor.rgb * dirtColor.a) + (inputColor.rgb * inputColor.a * (1 - dirtColor.a));

	::ApplyPerPixelLighting::
	::ApplyPerPixelFog::

	return float4(outputColor, inputColor.a);
#else
	return PS.Diffuse * dirtColor;
#endif
}

/* -------------------------------------------------------------------------- */

technique PedEffects
{
	pass Pass1
	{
		#if INSIDE_MINE
			VertexShader = compile vs_3_0 VertexShaderFunction();
			PixelShader = compile ps_3_0 PixelShaderFunction();
		#else
			DepthBias = -0.0002;
			VertexShader = compile vs_2_0 VertexShaderFunction();
			PixelShader = compile ps_2_0 PixelShaderFunction();
		#endif
	}
}
