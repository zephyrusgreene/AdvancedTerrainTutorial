#if OPENGL
	#define SV_POSITION POSITION
	#define VS_SHADERMODEL vs_3_0
	#define PS_SHADERMODEL ps_3_0
#else
	#define VS_SHADERMODEL vs_4_0_level_9_3
	#define PS_SHADERMODEL ps_4_0_level_9_3
#endif

//------- Constants --------
float4x4 xView;
float4x4 xProjection;
float4x4 xWorld;
float3 xLightDirection;
float xAmbient;
bool xEnableLighting;
float xWaveLength;
float xWaveHeight;
float3 xCamPos;

float xTime;
float3 xWindDirection;
float xWindForce;

float4 xClipPlane;
bool xEnableClipPlane;
float4 clipDistances;

//------- Texture Samplers --------

Texture xTexture;

sampler TextureSampler = sampler_state
{
    texture = <xTexture>;
    magfilter = LINEAR;
    minfilter = LINEAR;
    mipfilter = LINEAR;
    AddressU = mirror;
    AddressV = mirror;
};

//------- Texture Samplers --------
Texture xTexture0;
sampler TextureSampler0 = sampler_state
{
    texture = <xTexture0>;
    magfilter = LINEAR;
    minfilter = LINEAR;
    mipfilter = LINEAR;
    AddressU = wrap;
    AddressV = wrap;
};
Texture xTexture1;
sampler TextureSampler1 = sampler_state
{
    texture = <xTexture1>;
    magfilter = LINEAR;
    minfilter = LINEAR;
    mipfilter = LINEAR;
    AddressU = wrap;
    AddressV = wrap;
};
Texture xTexture2;
sampler TextureSampler2 = sampler_state
{
    texture = <xTexture2>;
    magfilter = LINEAR;
    minfilter = LINEAR;
    mipfilter = LINEAR;
    AddressU = mirror;
    AddressV = mirror;
};
Texture xTexture3;
sampler TextureSampler3 = sampler_state
{
    texture = <xTexture3>;
    magfilter = LINEAR;
    minfilter = LINEAR;
    mipfilter = LINEAR;
    AddressU = mirror;
    AddressV = mirror;
};

float4x4 xReflectionView;
Texture xReflectionMap;

sampler ReflectionSampler = sampler_state
{
    texture = <xReflectionMap>;
    magfilter = LINEAR;
    minfilter = LINEAR;
    mipfilter = LINEAR;
    AddressU = mirror;
    AddressV = mirror;
};
Texture xRefractionMap;

sampler RefractionSampler = sampler_state
{
    texture = <xRefractionMap>;
    magfilter = LINEAR;
    minfilter = LINEAR;
    mipfilter = LINEAR;
    AddressU = mirror;
    AddressV = mirror;
};

Texture xWaterBumpMap;

sampler WaterBumpMapSampler = sampler_state
{
    texture = <xWaterBumpMap>;
    magfilter = LINEAR;
    minfilter = LINEAR;
    mipfilter = LINEAR;
    AddressU = mirror;
    AddressV = mirror;
};

//------- Technique: Colored --------
struct ColVertexToPixel
{
    float4 Position : POSITION;
    float4 Color : COLOR0;
    float LightingFactor : TEXCOORD0;
};

struct ColPixelToFrame
{
    float4 Color : COLOR0;
};

ColVertexToPixel ColoredVS(float4 inPos : POSITION, float4 inColor : COLOR, float3 inNormal : NORMAL)
{
    ColVertexToPixel Output = (ColVertexToPixel) 0;
    float4x4 preViewProjection = mul(xView, xProjection);
    float4x4 preWorldViewProjection = mul(xWorld, preViewProjection);
    
    Output.Position = mul(inPos, preWorldViewProjection);
    Output.Color = inColor;
    
    float3 Normal = normalize(mul(normalize(inNormal), xWorld));
    Output.LightingFactor = 1;
    if (xEnableLighting)
        Output.LightingFactor = saturate(dot(Normal, -xLightDirection));
    
    return Output;
}

ColPixelToFrame ColoredPS(ColVertexToPixel PSIn)
{
    ColPixelToFrame Output = (ColPixelToFrame) 0;
    
    Output.Color = PSIn.Color;
    Output.Color.rgb *= saturate(PSIn.LightingFactor + xAmbient);
    
    return Output;
}

technique Colored
{
    pass Pass0
    {
        VertexShader = compile VS_SHADERMODEL ColoredVS();
        PixelShader = compile PS_SHADERMODEL ColoredPS();
    }
}

//------- Technique: Textured --------
struct TexVertexToPixel
{
    float4 Position : POSITION;
    float4 Color : COLOR0;
    float LightingFactor : TEXCOORD0;
    float2 TextureCoords : TEXCOORD1;
    
    float4 Clipping : TEXCOORD2;
};

struct TexPixelToFrame
{
    float4 Color : COLOR0;
};

TexVertexToPixel TexturedVS(float4 inPos : POSITION, float3 inNormal : NORMAL, float2 inTexCoords : TEXCOORD0)
{
    TexVertexToPixel Output = (TexVertexToPixel) 0;
    float4x4 preViewProjection = mul(xView, xProjection);
    float4x4 preWorldViewProjection = mul(xWorld, preViewProjection);
    
    Output.Position.w = 1;
    Output.Position = mul(inPos, preWorldViewProjection);
    Output.TextureCoords = inTexCoords;
    
    float3 Normal = normalize(mul(normalize(inNormal), xWorld));
    Output.LightingFactor = 1;
    if (xEnableLighting)
        Output.LightingFactor = saturate(dot(Normal, -xLightDirection));
    
    
    float4 inPosW = inPos;
    inPosW.w = 1;
    Output.Clipping = dot(mul(inPosW, xWorld), xClipPlane);
    
    return Output;
}

TexPixelToFrame TexturedPS(TexVertexToPixel PSIn)
{
    TexPixelToFrame Output = (TexPixelToFrame) 0;
    
    //if (xEnableClipPlane) 
            clip(PSIn.Clipping);
    
    Output.Color = tex2D(TextureSampler, PSIn.TextureCoords);
    Output.Color.rgb *= saturate(PSIn.LightingFactor + xAmbient);
    
    
    return Output;
}

technique Textured
{
    pass Pass0
    {
        VertexShader = compile VS_SHADERMODEL TexturedVS();
        PixelShader = compile PS_SHADERMODEL TexturedPS();
    }
}

struct MTVertexToPixel
{
    float4 Position : POSITION;
    float4 Color : COLOR0;
    float3 Normal : TEXCOORD0;
    float2 TextureCoords : TEXCOORD1;
    float4 LightDirection : TEXCOORD2;
    float4 TextureWeights : TEXCOORD3;
    float Depth : TEXCOORD4;
    float4 Clipping : TEXCOORD5;
};

MTVertexToPixel MultiTexturedVS(float4 inPos : POSITION, float3 inNormal : NORMAL, float2 inTexCoords : TEXCOORD0, float4 inTexWeights : TEXCOORD1)
{
    MTVertexToPixel Output = (MTVertexToPixel) 0;
    float4x4 preViewProjection = mul(xView, xProjection);
    float4x4 preWorldViewProjection = mul(xWorld, preViewProjection);   
    
    Output.Position.w = 1;
    float4 inPosW = inPos;
    inPosW.w = 1;
    Output.Clipping = dot(mul(inPosW, xWorld), xClipPlane);
    
    Output.Position = mul(inPos, preWorldViewProjection);
    Output.Normal = mul(normalize(inNormal), xWorld);
    Output.TextureCoords = inTexCoords;
    Output.LightDirection.xyz = -xLightDirection;
    Output.LightDirection.w = 1;
    Output.TextureWeights = inTexWeights;
    
    Output.Depth = Output.Position.z / Output.Position.w;
    
    
    //if (xEnableClipPlane)
    //{
        
    //    clipDistances = (float4) 0;
    //    clipDistances.x = dot(Output.Position, xClipPlane);
    //    clipDistances.y = 0;
    //    clipDistances.z = 0;
    //    clipDistances.w = 0;
 
    //    Output.Position = mul(mul(mul(Output.Position, xWorld), xView), xProjection);
    //}

    return Output;
}

struct MTPixelToFrame
{
    float4 Color : COLOR0;
};

MTPixelToFrame MultiTexturedPS(MTVertexToPixel PSIn)
{    
    clip(PSIn.Clipping);
    
    MTPixelToFrame Output = (MTPixelToFrame) 0;

    float lightingFactor = 1;
    if (xEnableLighting)
        lightingFactor = saturate(saturate(dot(PSIn.Normal, PSIn.LightDirection)) + xAmbient);
    

    float blendDistance = 0.99f;
    float blendWidth = 0.005f;
    float blendFactor = clamp((PSIn.Depth - blendDistance) / blendWidth, 0, 1);
    float4 farColor;
    
    farColor = tex2D(TextureSampler0, PSIn.TextureCoords) * PSIn.TextureWeights.x;
    farColor += tex2D(TextureSampler1, PSIn.TextureCoords) * PSIn.TextureWeights.y;
    farColor += tex2D(TextureSampler2, PSIn.TextureCoords) * PSIn.TextureWeights.z;
    farColor += tex2D(TextureSampler3, PSIn.TextureCoords) * PSIn.TextureWeights.w;

    float4 nearColor;
    float2 nearTextureCoords = PSIn.TextureCoords * 3;
    nearColor = tex2D(TextureSampler0, nearTextureCoords) * PSIn.TextureWeights.x;
    nearColor += tex2D(TextureSampler1, nearTextureCoords) * PSIn.TextureWeights.y;
    nearColor += tex2D(TextureSampler2, nearTextureCoords) * PSIn.TextureWeights.z;
    nearColor += tex2D(TextureSampler3, nearTextureCoords) * PSIn.TextureWeights.w;
    
    
    
    Output.Color = lerp(nearColor, farColor, blendFactor);
    Output.Color *= lightingFactor;
    //if (clipDistances.x)
    //{
    //    //if (Output.Color.r < 0 || Output.Color.g < 0 || Output.Color.b < 0 || Output.Color.a < 0)
    //    //    Output.Color.r = 1;
    //    clip(clipDistances);
    //}
    
    
    return Output;
    
}

technique MultiTextured
{
    pass Pass0
    {
        VertexShader = compile VS_SHADERMODEL MultiTexturedVS();
        PixelShader = compile PS_SHADERMODEL MultiTexturedPS();
    }
}

//------- Technique: Water --------
struct WVertexToPixel
{
    float4 Position : POSITION;
    float4 ReflectionMapSamplingPos : TEXCOORD1;
    float2 BumpMapSamplingPos : TEXCOORD2;
    float4 RefractionMapSamplingPos : TEXCOORD3;
    float4 Position3D : TEXCOORD4;
    float4 Clipping : TEXCOORD5;
};

struct WPixelToFrame
{
    float4 Color : COLOR0;
};

WVertexToPixel WaterVS(float4 inPos : POSITION, float2 inTex : TEXCOORD)
{
    WVertexToPixel Output = (WVertexToPixel) 0;    
     
    float4x4 worldViewProjection = mul(xWorld, mul(xView, xProjection)); 
    float4x4 viewProjection = mul(xView, xProjection);
    float4x4 reflectWorldViewProjection = mul(xWorld, mul(xReflectionView, xProjection));

    Output.Position = mul(inPos, worldViewProjection);
    Output.RefractionMapSamplingPos = mul(inPos, worldViewProjection); 
    Output.ReflectionMapSamplingPos = mul(inPos, reflectWorldViewProjection);
 
    Output.Position3D = mul(inPos, xWorld);
    
    //float3 windDir = normalize(xWindDirection);
    //float3 perpDir = cross(xWindDirection, float3(0, 1, 0));
    //float ydot = dot(inTex, xWindDirection.xz);
    //float xdot = dot(inTex, perpDir.xz);
    //float2 moveVector = float2(xdot, ydot);
    //moveVector.y += xTime * xWindForce;
    //Output.BumpMapSamplingPos = moveVector / xWaveLength;
    
    return Output;
}

WPixelToFrame WaterPS(WVertexToPixel PSIn)
{
    WPixelToFrame Output = (WPixelToFrame) 0;
        
    float4 bumpColor = tex2D(WaterBumpMapSampler, PSIn.BumpMapSamplingPos);
    float2 perturbation = xWaveHeight * (bumpColor.rg - 0.5f) * 2.0f;
    
    float2 ProjectedTexCoords;
    ProjectedTexCoords.x = PSIn.ReflectionMapSamplingPos.x * 0.5f / PSIn.ReflectionMapSamplingPos.w + 0.5f;
    ProjectedTexCoords.y = -PSIn.ReflectionMapSamplingPos.y * 0.5f / PSIn.ReflectionMapSamplingPos.w + 0.5f;
    float2 perturbatedTexCoords = ProjectedTexCoords + perturbation;
    float4 reflectiveColor = tex2D(ReflectionSampler, perturbatedTexCoords);
    
    float2 ProjectedRefrTexCoords;
    ProjectedRefrTexCoords.x = PSIn.RefractionMapSamplingPos.x * 0.5f / PSIn.RefractionMapSamplingPos.w + 0.5f;
    ProjectedRefrTexCoords.y = -PSIn.RefractionMapSamplingPos.y * 0.5f / PSIn.RefractionMapSamplingPos.w + 0.5f;
    float2 perturbatedRefrTexCoords = ProjectedRefrTexCoords + perturbation;
    float4 refractiveColor = tex2D(RefractionSampler, perturbatedRefrTexCoords);
    
    float3 eyeVector = normalize(xCamPos - PSIn.Position3D);
    float3 normalVector = (bumpColor.rbg - 0.5f) * 2.0f; 
    float fresnelTerm = dot(eyeVector, normalVector);
    float4 combinedColor = lerp(reflectiveColor, refractiveColor, fresnelTerm * 2);
    //Output.Color = combinedColor;
    
    float4 dullColor = float4(0.3f, 0.3f, 0.5f, 1.0f);
    Output.Color = lerp(combinedColor, dullColor, 0.05f);
    
    //float4 redColor = float4(1, 0, 0, 1);    
    //Output.Color = lerp(combinedColor, redColor, 0.5f);
    
    float3 reflectionVector = -reflect(xLightDirection, normalVector);
    float specular = dot(normalize(reflectionVector), normalize(eyeVector));
    specular = pow(specular, 256);
    Output.Color.rgb += specular; 
    
    return Output;
}

technique Water
{
    pass Pass0
    {
        VertexShader = compile VS_SHADERMODEL WaterVS();
        PixelShader = compile PS_SHADERMODEL WaterPS();
    }
} 


