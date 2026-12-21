// Variáveis de movimento
move_direction = 0;
move_speed = 3.125;
x_speed = 0;
subpixel_x = 0;
move_hspeed = 0;

#region // Funções de movimento

/// @function get_move_direction(_right, _left)
/// @description Calcula a direção horizontal de movimento com base nos inputs do jogador.
/// @param {Bool} _right Indica se o input de movimento para a direita está ativo.
/// @param {Bool} _left Indica se o input de movimento para a esquerda está ativo.
/// @returns {Real} Direção de movimento: -1 (esquerda), 0 (neutro) ou 1 (direita).
function get_move_direction(_right, _left){
	return (_right - _left);
}

/// @function calculate_x_speed()
/// @description Calcula a velocidade no eixo x usando a velocidade base e a direção atual
/// da entidade.
/// @returns {Real} Velocidade horizontal resultante.
function calculate_x_speed(){
    return (move_speed * move_direction);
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
        _movement += sign(move_direction);
        subpixel_x--;
    }
    return _movement;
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
	resolve_solid_collision();
	x += move_hspeed;	
}

/// @function handle_vertical_collision()
/// @description Gerencia as colisões horizontais e aplica o deslocamento restante
/// da entidade.
function handle_vertical_collision(){
	return;
}

#endregion

#region // Funções para resolver colisão


/// @function resolve_solid_collision()
/// @description Verifica e resolve colisões horizontais com objetos sólidos, aproximando 
/// a entidade do obstáculo pixel a pixel. Interrompe o deslocamento horizontal ao resolver a colisão.
function resolve_solid_collision(){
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

#endregion

#region // Funções para detectar colisão

/// @function check_solid_collision(_x, _y)
/// @description Verifica se existe uma colisão com um objeto sólido.
/// @param {Real} _x Coordenada horizontal de verificação.
/// @param {Real} _y Coordenada vertical de verificação.
/// @returns {Bool} Indica se existe uma colisão.
function check_solid_collision(_x, _y){
	return place_meeting(_x, _y, obj_solid);
}

#endregion