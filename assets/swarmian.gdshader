shader_type canvas_item;

uniform float wave_speed = 32.0;
uniform float wave_frequency = 128.0;
uniform float wave_amplitude = 0.04;

uniform float hash = 1.0;

//uniform float offset: hint_range(0, 7, 1);
//uniform float hp_val:hint_range(0.0, 1.0, 0.1) = 1.0;

varying float hp_val;
varying float offset;

void vertex()
{
	hp_val = INSTANCE_CUSTOM.r;
	offset = INSTANCE_CUSTOM.g;
}
void fragment() {
	float x = (UV.x + offset) * 0.125;
	vec2 uv = vec2(x,UV.y);
    float wave = sin(wave_frequency * uv.x - TIME * wave_speed + hash) * wave_amplitude;
    vec4 distorted = textureLod(TEXTURE, vec2(uv.x + wave,uv.y),0.0);
	
    COLOR = distorted;
	
    float brightness = 0.2126 * COLOR.r + 0.7152 * COLOR.g + 0.0722 * COLOR.b;
    vec3 res = vec3(brightness);
	
    COLOR.rgb = mix(res, COLOR.rgb, hp_val*hp_val);
}