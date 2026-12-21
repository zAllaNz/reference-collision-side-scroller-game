// Variáveis de movimento
move_direction = 0;
move_speed = 3.125;
x_speed = 0;
subpixel_x = 0;
move_hspeed = 0;

#region // funções do objeto

/// @function get_move_direction(_right, _left)
/// @description Calcula a direção horizontal de movimento com base nos inputs do jogador.
/// @param {Bool} _right Indica se o input de movimento para a direita está ativo.
/// @param {Bool} _left Indica se o input de movimento para a esquerda está ativo.
/// @returns {Real} Direção de movimento: -1 (esquerda), 0 (neutro) ou 1 (direita).
function get_move_direction(_right, _left){
	// Calcula a direção de movimento pela diferença entre os inputs.
    // -1: Movimento para a esquerda.
    //  0: Nenhum input ou ambos os inputs ativos.
    //  1: Movimento para a direita.
	return (_right - _left);
}

/// @function calculate_x_speed()
/// @description Calcula a velocidade no eixo x usando a velocidade base e a direção atual
/// da entidade.
/// @returns {Real} Velocidade horizontal resultante.
function calculate_x_speed(){
    // Multiplica a velocidade de movimento pela direção atual.
    // Valor negativo: movimento para a esquerda.
    // Valor neutro: ausência de movimento.
    // Valor positivo: movimento para a direita.
    return (move_speed * move_direction);
}

/// @function calculate_subpixel_x()
/// @description Calcula o deslocamento horizontal em pixels inteiros, acumulando os subpixels
/// para os próximos frames.
/// Reinicia o acumulador quando a velocidade não possui parte fracionária.
/// @returns {Real} Deslocamento horizontal inteiro da entidade.
function calculate_subpixel_x(){
	// Obtém apenas a parte fracionária da velocidade
	var _rest = abs(frac(x_speed));
	// Acumula ou reinicia os subpixels horizontais.
	if(_rest != 0){
		subpixel_x += _rest;
	}
	else{
		subpixel_x = 0;
	}
	// Calcula o deslocamento horizontal truncada.
	var _movement = x_speed - (_rest * move_direction);
	// Adiciona um pixel ao deslocamento quando o acumulador atinge pelo menos um pixel inteiro.
    if (subpixel_x >= 1) {
        _movement += sign(move_direction);
        subpixel_x--;
    }

    return _movement;
}

/// @function handle_collisions()
/// @description Gerencia as colisões horizontais e verticais da entidade.
function handle_collisions() {

    // Verificações de colisões horizontais da entidade.
    handle_horizontal_collision();

    // Verificações de colisões verticais da entidade.
    handle_vertical_collision();
}

function handle_horizontal_collision(){
	return;
}

function handle_vertical_collision(){
	return;
}

#endregion