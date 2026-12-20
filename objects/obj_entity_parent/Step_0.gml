// Input do teclado
var right = keyboard_check(ord("D"));
var left = keyboard_check(ord("A"));

move_direction = get_move_direction(right, left);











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