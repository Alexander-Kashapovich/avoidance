shader_type canvas_item;

uniform float hash = 1.0;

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
	
    COLOR = texture(TEXTURE,uv);
	
    float brightness = 0.2126 * COLOR.r + 0.7152 * COLOR.g + 0.0722 * COLOR.b;
    vec3 res = vec3(brightness);
	
    COLOR.rgb = mix(res, COLOR.rgb, hp_val*hp_val);
}