uniform textureCube probe;
uniform vec3 ambient;

// const vec3 CAMLIGHT_OFFSET = vec3(1.5, .5, -2.);
const vec3 CAMLIGHT_OFFSET = vec3(0.0, 2.0, -2.5);
const vec3 CAMLIGHT_COLOR = vec3(2.);

const float MAX_LOD = 10.;
const float MIN_LOD = 4.6;
const float DIFFUSE_LOD = 7.;
const float DIFFUSE_GAIN = 1.;
const float SPEC_GAIN = .01;
const float CAMLIGHT_SPEC = 10.;

vec3 probeSample(vec3 dir, float lod) {
    return textureLod(samplerCube(probe, Sampler), dir, lod).rgb;
}

vec4 lovrmain() {
    vec4 base = DefaultColor;
    float metal = clamp(Material.metalness * getPixel(MetalnessTexture, UV).b, 0., 1.);
    float rough = clamp(Material.roughness * getPixel(RoughnessTexture, UV).g, .02, 1.);

    vec3 N = normalize(Normal);
    vec3 V = normalize(CameraPositionWorld - PositionWorld);
    vec3 R = reflect(-V, N);

    float F0 = mix(.04, .6, metal);
    float fresnel = F0 + (1. - F0) * pow(1. - max(dot(N, V), 0.), 5.);

    vec3 diffuse = probeSample(N, DIFFUSE_LOD) * DIFFUSE_GAIN;
    vec3 specular = probeSample(R, mix(MIN_LOD, MAX_LOD, rough)) * SPEC_GAIN;

    // point light
    vec3 toLight = CameraPositionWorld + CAMLIGHT_OFFSET - PositionWorld;
    float d2 = dot(toLight, toLight);
    vec3 L = toLight * inversesqrt(max(d2, .0001));
    float att = 1. / (1. + d2);
    float ndl = dot(N, L);

    diffuse += CAMLIGHT_COLOR * max(ndl, 0.) * att;

    vec3 H = normalize(L + V);
    float shininess = mix(6., 100., pow(1. - rough, 2.));
    float spec = pow(max(dot(N, H), 0.), shininess) * clamp(ndl * 4., 0., 1.);
    vec3 camSpec = CAMLIGHT_COLOR * spec * att * CAMLIGHT_SPEC;

    vec3 tint = base.rgb / max(max(base.r, max(base.g, base.b)), .001);
    vec3 specTint = mix(vec3(1.), tint, metal);
    float specStrength = 2.;

    vec3 col = base.rgb * (ambient + diffuse * (1. - metal));
    col += Material.glow.rgb * 0.4;
    col += specular * specTint * fresnel * (1. - rough) * specStrength;
    col += camSpec * specTint * fresnel * 2.;

    return vec4(col, base.a);
}
