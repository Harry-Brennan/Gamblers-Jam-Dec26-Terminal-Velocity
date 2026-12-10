shader_type canvas_item;
uniform sampler2D SCREEN_TEXTURE:hint_screen_texture,filter_linear;
// 鱼眼效果强度控制
uniform float fish_intensity : hint_range(0.0, 2.0) = 1.0;


//motion blur
uniform float blur_intensity : hint_range(0.0, 2.0) = 1.0;
uniform float blur_falloff : hint_range(0.0, 1.0) = 0.5;
uniform int blur_samples : hint_range(0, 64) = 16;
uniform vec2 blur_center = vec2(0.5, 0.5);

void fragment() {
    // 获取屏幕分辨率
    vec2 iResolution = vec2(textureSize(SCREEN_TEXTURE, 0));
    // 基础UV坐标（适配Godot坐标系）
    vec2 uv = UV;
    uv.y = 1.0 - uv.y; // 翻转Y轴

    // 宽高比计算
    float aspectRatio = iResolution.x / iResolution.y;

    // 计算强度参数
    float strength = fish_intensity * 0.03;
    vec2 intensity = vec2(
        strength * aspectRatio,
        strength * aspectRatio
    );

    // 坐标转换到[-1, 1]范围
    vec2 coords = uv;
    coords = (coords - 0.5) * 2.0;

    // 计算坐标偏移量
    vec2 realCoordOffs;
    realCoordOffs.x = (1.0 - coords.y * coords.y) * intensity.y * coords.x;
    realCoordOffs.y = (1.0 - coords.x * coords.x) * intensity.x * coords.y;

    // 应用偏移
    vec2 fuv = uv - realCoordOffs;
    // 边界检查
    if(fuv.x < 0.0 || fuv.x > 1.0 || fuv.y < 0.0 || fuv.y > 1.0) {
        COLOR = vec4(0.0); // 超出范围显示黑
		vec4 color = texture(SCREEN_TEXTURE,fuv);
		COLOR.rgb=mix(color.rgb,color.bgr,length(fuv-0.5));
    } else {
        // 采样时再次翻转Y轴适配Godot坐标系
        fuv.y = 1.0 - fuv.y;
        COLOR = texture(SCREEN_TEXTURE, fuv);
		vec4 color = texture(SCREEN_TEXTURE,fuv);
		COLOR.rgb=mix(color.rgb,color.bgr,length(fuv-0.5));
    }
	
	//vec2 blur_uv = SCREEN_UV;
	//vec2 dir = blur_uv - clamp(blur_center, vec2(0.0), vec2(1.0));
//
	//float dist = length(dir) * 2.0;
	//float fall = pow(min(dist, 1.0), 3.0 * blur_falloff);
	//float step_scale = blur_intensity / float(blur_samples) * 0.05;
//
	//vec4 color = texture(SCREEN_TEXTURE, SCREEN_UV);
//
	//for (int i = 1; i <= blur_samples; i++) {
		//float fi = float(i);
		//float offset = fi * step_scale * fall;
		//color += texture(SCREEN_TEXTURE, blur_uv - dir * offset);
	//}
//
	//color /= float(blur_samples + 1);
	//COLOR = color;
	
	
}