// Variáveis de movimento
move_direction = 0;
current_move_speed = 0;
move_speed = 3.125;
speed_deceleration_slope_45 = 0.707;
speed_aceleration_slope_45 = 1.1;
speed_deceleration_slope_22 = 0.924;
speed_aceleration_slope_22 = 1.1;
x_speed = 0;
y_speed = 0;
subpixel_x = 0;
subpixel_y = 0;
move_hspeed = 0;
move_vspeed = 0;
gravity_force = 0.275;
max_fall_speed = 8;
floor_platform = noone;
instance_list_floor_platform = ds_list_create();

jump_speed = 5.65;
jump_buffer_timer = 0;
jump_buffer_frames = 4;
jump_hold_timer = 0;
jump_hold_frames = 10;

#region // Funções de movimento

/// @function apply_gravity()
/// @description Aplica a aceleração gravitacional à entidade, respeitando o limite máximo de velocidade de queda.
function apply_gravity(){
	y_speed = min(y_speed + gravity_force, max_fall_speed);
}

/// @function calculate_subpixel_x()
/// @description Calcula o deslocamento horizontal em pixels inteiros, acumulando os subpixels
/// para os próximos frames.
/// Reinicia o acumulador quando a velocidade não possui parte fracionária.
/// @returns {Real} Deslocamento horizontal inteiro da entidade.
function calculate_subpixel_x(){
	var _rest = abs(frac(x_speed));
	if(_rest != 0){
		subpixel_x += _rest;
	}
	else{
		subpixel_x = 0;
	}
	var _movement = x_speed - (_rest * move_direction);
    if (subpixel_x >= 1) {
        _movement += move_direction;
        subpixel_x--;
    }
    return _movement;
}

/// @function calculate_subpixel_y()
/// @description Calcula o deslocamento vertical em pixels inteiros, acumulando os subpixels
/// para os próximos frames.
/// Reinicia o acumulador quando a velocidade não possui parte fracionária.
/// @returns {Real} Deslocamento vertical inteiro da entidade.
function calculate_subpixel_y(){
	var _dir = sign(y_speed)
	var _rest = abs(frac(y_speed));
	subpixel_y += _rest;
	var _movement = y_speed - (_rest * _dir);
    if (subpixel_y >= 1) {
        _movement += _dir;
        subpixel_y--;
    }
    return _movement;
}

/// @function calculate_x_speed()
/// @description Calcula a velocidade no eixo x usando a velocidade base e a direção atual
/// da entidade.
/// @returns {Real} Velocidade horizontal resultante.
function calculate_x_speed(){
    return current_move_speed * move_direction;
}

/// @function drop_through_platform()
/// @description Permite que uma entidade atravesse para baixo uma plataforma semissólida.
/// @param {Bool} _down Indica se o botão de movimento para a baixo está pressionado.
/// @param {Bool} _jump Indica se o botão de salto está pressionado.
function drop_through_platform(_down, _jump){
    if(!_down){
        return;
    }
	if(!_jump){
        return;
    }
    if(floor_platform == noone){
        return;
    }
    if(!is_object_or_child(floor_platform.object_index, obj_semisolid)){
        return false;
    }
    floor_platform = noone;
    y++;
}

/// @function get_move_direction(_right, _left)
/// @description Calcula a direção horizontal de movimento com base nos inputs do jogador.
/// @param {Bool} _right Indica se o input de movimento para a direita está ativo.
/// @param {Bool} _left Indica se o input de movimento para a esquerda está ativo.
/// @returns {Real} Direção de movimento: -1 (esquerda), 0 (neutro) ou 1 (direita).
function get_move_direction(_right, _left){
	return (_right - _left);
}

/// @function update_movement_speed()
/// @description Calcula a velocidade horizontal resultante da entidade considerando a 
/// velocidade base, a direção do movimento e a inclinação da plataforma atual. Aplica multiplicadores de 
/// aceleração e/ou desaceleração de acordo com a colisão da entidade.
/// @returns {real} Velocidade resultante após aplicar os multiplicadores.
function update_movement_speed(){
	var resultant_velocity = move_speed;
	if(move_direction == 0){
		return resultant_velocity;
	}
	if(floor_platform == noone){
		return resultant_velocity;
	}
	var floor_platform_object = floor_platform.object_index;
	if(floor_platform_object == obj_solid){
		return resultant_velocity;
	}
	if(check_going_up_slope()){
		if(is_object_or_child(floor_platform_object, obj_slope_22)){
			return resultant_velocity * speed_deceleration_slope_22;
		}
		return resultant_velocity * speed_deceleration_slope_45;
	}
	else if(check_going_down_slope()){
		if(is_object_or_child(floor_platform_object, obj_slope_22)){
			return resultant_velocity * speed_aceleration_slope_22;
		}
		return resultant_velocity * speed_aceleration_slope_45;
	}
	return resultant_velocity;
}

#region // Funções de pulo

/// @function handle_jump(_jump, _jump_pressed)
/// @description Gerencia o salto da entidade, incluindo o armazenamento do input e a sustentação do salto.
/// @param {Bool} _jump Indica se o botão está pressionado.
/// @param {Bool} _jump_pressed Indica se o botão foi pressionado neste frame.
function handle_jump(_jump, _jump_pressed){
	update_jump_buffer(_jump_pressed);
	start_jump(_jump_pressed);
	handle_jump_hold(_jump);
	jump_buffer_timer = max(0, jump_buffer_timer - 1);
}

/// @function handle_jump_hold(_jump)
/// @description Sustenta o salto enquanto o botão estiver pressionado e houver tempo de sustentação disponível.
/// @param {Bool} _jump Indica se o botão de salto está pressionado.
function handle_jump_hold(_jump){
	if(!_jump){
		jump_hold_timer = 0;
		return;
	}
	if(jump_hold_timer <= 0){
		return;
	}
	if(check_solid_collision(x, y - 1)){
		jump_hold_timer = 0;
		return;
	}
	y_speed = -jump_speed;
	jump_hold_timer--;
}

/// @function update_jump_buffer(_jump_pressed)
/// @description Armazena temporariamente o input de salto.
/// @param {Bool} _jump_pressed Indica se o botão de salto foi acionado.
function update_jump_buffer(_jump_pressed) {
    if (_jump_pressed) {
        jump_buffer_timer = jump_buffer_frames;
    }
}

/// @function start_jump()
/// @description Verifica e executa se as condições necessárias são atendidas e inicia o salto.
/// @param {Bool} _jump Indica se o botão está pressionado.
function start_jump(_jump_pressed){
	if(!_jump_pressed){
		return;
	}
	if(!is_grounded()){
		return;
	}
	if(check_solid_collision(x, y - 1)){
		return;
	}
	if(jump_buffer_timer <= 0){
		return;
	}
	y_speed = -jump_speed;
	jump_hold_timer = jump_hold_frames;
}

#endregion

/// @function reset_vertical_movement()
/// @description Reinicia a velocidade vertical e o acumulador de subpixels quando a entidade está colindo verticalmente 
/// com o objeto referenciado.
function reset_vertical_movement(){
	if(!is_grounded()){
		return;
	}
	y_speed = 0;
	subpixel_y = 0;
}

#endregion

#region // Funções para manipular colisão

/// @function handle_collisions()
/// @description Gerencia as colisões da entidade.
function handle_collisions() {
    handle_horizontal_collision();
    handle_vertical_collision();
}

/// @function handle_horizontal_collision()
/// @description Gerencia as colisões horizontais e aplica o deslocamento restante
/// da entidade.
function handle_horizontal_collision(){
	if(move_hspeed == 0){
		return;
	}
	resolve_horizontal_collision();
	x += move_hspeed;	
}

/// @function handle_vertical_collision()
/// @description Gerencia as colisões horizontais e aplica o deslocamento restante
/// da entidade.
function handle_vertical_collision(){
	detect_floor_collision();
	resolve_vertical_collision();
	y += move_vspeed;
	reset_vertical_movement();
	update_floor_platform();
}

/// @function update_floor_platform()
/// @description Atualiza a referência da plataforma atual, removendo-a quando a entidade não está mais colidindo.
function update_floor_platform(){
	if(is_grounded()){
		return;
	}
	if(place_meeting(x, y + move_vspeed + 1, floor_platform)){
		return;
	}
	floor_platform = noone;
}

#endregion

#region // Funções para resolver colisão


/// @function resolve_horizontal_collision()
/// @description Verifica e resolve as colisões horizontais da entidade com outras plataformas.
function resolve_horizontal_collision(){
	resolve_horizontal_slope_collision();
	resolve_horizontal_solid_collision();
}

/// @function resolve_horizontal_solid_collision()
/// @description Verifica e resolve colisões horizontais com objetos sólidos, aproximando 
/// a entidade do obstáculo pixel a pixel. Interrompe o deslocamento horizontal ao resolver a colisão.
function resolve_horizontal_solid_collision(){
	var _dir = sign(move_hspeed);
	if(!check_solid_collision(x + move_hspeed, y)){
		return;
	}
	repeat(abs(move_hspeed)){
		if(check_solid_collision(x + _dir, y)){
			break;
		}
		x += _dir;
	}
	move_hspeed = 0;
}

/// @function resolve_horizontal_slope_collision()
/// @description Gerencia a resolução de colisões horizontais com slopes, executando 
/// as verificações necessárias para subir ou descer inclinações durante o movimento horizontal do 
/// personagem.
function resolve_horizontal_slope_collision(){
	resolve_going_up_slope();
	resolve_going_down_slope();
}

/// @function resolve_going_up_slope()
/// @description Corrige a posição vertical do personagem ao subir uma slope. Verifica se existe
/// uma inclinação à frente e se há espaço livre acima para realizar a movimentação. Ajusta a posição Y
/// progressivamente até eliminar a colisão com a inclinação.
function resolve_going_up_slope(){
	if(!check_any_slope_collision(x + move_hspeed, y)){
		return;
	}
	if(check_any_slope_collision(x + move_hspeed, y - abs(move_hspeed))){
		return;
	}
	repeat(abs(move_hspeed)){
		if(!check_any_slope_collision(x + move_hspeed, y)){
			break;
		}
		y--;
	}
}

/// @function resolve_going_down_slope()
/// @description Corrige a posição vertical do personagem ao descer uma slope. Verifica a 
/// existência de uma inclinação na posição de origem e a presença de uma superfície sólida abaixo da posição 
/// futura do personagem. Ajusta a posição Y progressivamente para acompanhar a descida da inclinação, 
/// interrompendo a correção quando encontra uma colisão sólida.
function resolve_going_down_slope(){
	if(!check_any_slope_collision(x - move_hspeed, y + 1)){
		return;
	}
	if(!check_any_platform_collision(x + move_hspeed, y + abs(move_hspeed) + 1)){
		return;
	}
	repeat(abs(move_hspeed)){
		if(check_semisolid_collision(x + move_hspeed, y + 1)){
			break;
		}
		if(check_solid_collision(x + move_hspeed, y + 1)){
			break;
		}
		y++;
	}
}

/// @function resolve_vertical_collision()
/// @description Verifica e resolve colisões verticais com a plataforma que a entidade está em 
/// contato, aproximando a entidade do obstáculo pixel a pixel. Interrompe o deslocamento vertical ao resolver 
/// a colisão.
function resolve_vertical_collision(){
	if(!check_solid_collision(x, y + move_vspeed) and !place_meeting(x, y + move_vspeed, floor_platform)){
		return;
	}
	var _dir = sign(move_vspeed);
	var _has_floor = instance_exists(floor_platform);
	var _target = _has_floor ? floor_platform : obj_solid;
	repeat(abs(move_vspeed)){
		if(place_meeting(x, y + _dir, _target)){
			break;
		}
		y += _dir;
	}
	move_vspeed = 0;
	y_speed = 0;
}

#endregion

#region // Funções para detectar colisão

/// @function check_going_up_slope()
/// @description Verifica se a entidade está subindo em um slope.
/// @returns {Bool} Indica se está subindo o slope.
function check_going_up_slope(){
	if(!check_any_slope_collision(x + move_direction * 2, y)){
		return false;
	}
	if(check_any_slope_collision(x + move_direction * 2, y - abs(move_direction * 2))){
		return false;
	}
	return true;
}

/// @function check_going_down_slope()
/// @description Verifica se a entidade está descendo em um slope.
/// @returns {Bool} Indica se está descendo o slope.
function check_going_down_slope(){
	if(!check_any_slope_collision(x - move_direction, y + 1)){
		return false;
	}
	if(!check_any_platform_collision(x + move_direction, y + abs(move_direction) + 1)){
		return false;
	}
	return true;
}

/// @function check_any_slope_collision(_x, _y)
/// @description Verifica se existe uma colisão com uma slope sólida ou semissólida.
/// @param {Real} _x Coordenada horizontal de verificação.
/// @param {Real} _y Coordenada vertical de verificação.
/// @returns {Bool} Indica se existe uma colisão com qualquer tipo de slope.
function check_any_slope_collision(_x, _y){
	var _slopes = [obj_slope, obj_semisolid_slope];
    return place_meeting(_x, _y, _slopes);
}

/// @function check_any_platform_collision(_x, _y)
/// @description Verifica se existe colisão com uma plataforma sólida ou semissólida.
/// @param {Real} _x Coordenada horizontal de verificação.
/// @param {Real} _y Coordenada vertical de verificação.
/// @returns {Bool} Indica se existe colisão com qualquer tipo de plataforma.
function check_any_platform_collision(_x, _y){
    var _platforms = [obj_solid, obj_semisolid];
    return place_meeting(_x, _y, _platforms);
}

/// @function check_solid_collision(_x, _y)
/// @description Verifica se existe uma colisão com um objeto sólido.
/// @param {Real} _x Coordenada horizontal de verificação.
/// @param {Real} _y Coordenada vertical de verificação.
/// @returns {Bool} Indica se existe uma colisão.
function check_solid_collision(_x, _y){
	return place_meeting(_x, _y, obj_solid);
}

/// @function check_semisolid_collision(_x, _y)
/// @description Verifica se existe uma colisão com um objeto semisólido.
/// @param {Real} _x Coordenada horizontal de verificação.
/// @param {Real} _y Coordenada vertical de verificação.
/// @returns {Bool} Indica se existe uma colisão.
function check_semisolid_collision(_x, _y){
	return place_meeting(_x, _y, obj_semisolid);
}

/// @function check_slope_collision(_x, _y)
/// @description Verifica se existe uma colisão com uma slope platform.
/// @param {Real} _x Coordenada horizontal de verificação.
/// @param {Real} _y Coordenada vertical de verificação.
/// @returns {Bool} Indica se existe uma colisão.
function check_slope_collision(_x, _y){
	return place_meeting(_x, _y, obj_slope);
}

/// @function detect_floor_collision()
/// @description Detecta possíveis colisões com plataformas abaixo da entidade, verificando individualmente as instâncias encontradas de acordo com seu tipo de objeto. 
/// Armazena em floor_platform a referência da plataforma que apresenta colisão na posição de destino vertical.
function detect_floor_collision(){
	if(move_vspeed < 0){
		return;
	}
	ds_list_clear(instance_list_floor_platform);
	var _instance_list_size = instance_place_list(x, y + move_vspeed + 1, obj_platform_parent, instance_list_floor_platform, true);
	for(var i = 0; i < _instance_list_size; i++){
		var _instance_object = instance_list_floor_platform[|i];
		var _instance_object_name = _instance_object.object_index;
		if(is_object_or_child(_instance_object_name, obj_slope)){
			if(place_meeting(x, y + 1, _instance_object)){
				var _aux_list = ds_list_create();
				var _aux_len = instance_place_list(x, y + 1, obj_platform_parent, _aux_list, false);
				if(_aux_len == 1){
					floor_platform = _instance_object;
				}
				ds_list_destroy(_aux_list);
			}
		}
		else if(is_object_or_child(_instance_object_name, obj_semisolid_slope) and (bbox_bottom <= _instance_object.bbox_bottom)){
			if(!place_meeting(x, y, obj_semisolid_slope) and !check_solid_collision(x, y + 1)){
				floor_platform = _instance_object;
			}
		}
		else if(_instance_object_name == obj_semisolid){
			if(bbox_bottom <= _instance_object.bbox_top){
				floor_platform = _instance_object;
			}
		}
		else if(_instance_object_name == obj_solid){
			if(place_meeting(x, y + 1, _instance_object)){
				floor_platform = _instance_object;
			}
		}
	}
}

/// @function is_grounded()
/// @description Verifica se a entidade está colidindo sobre a plataforma atualmente referenciada.
/// @returns {Bool} Indica se a entidade está no chão.
function is_grounded(){
	if(!instance_exists(floor_platform)){
		return false;
	}
	return place_meeting(x, y + 1, floor_platform);
}

#endregion

#region // Funções utilitárias de Objetos

/// @function is_object_or_child(_obj, _parent)
/// @description Verifica se um objeto é igual ao objeto de referência ou se é descendente dele na hierarquia de objetos.
/// @param {Object} _obj Objeto que será verificado.
/// @param {Object} _parent Objeto de referência ou ancestral.
/// @returns {Bool} Retorna true se o objeto for igual ao objeto de referência ou descendente dele; caso contrário, retorna false.
function is_object_or_child(_obj, _parent) {
    return (_obj == _parent) || object_is_ancestor(_obj, _parent);
}

#endregion