#region // Ações disponíveis para o usuário

enum InputAction {
    MOVE_RIGHT,
    MOVE_LEFT,
	MOVE_DOWN,
    JUMP,
    COUNT
}

#endregion

#region // Funções para configurar inputs

/// @function initialize_input()
/// @description Inicializa o sistema de inputs, criando o array global
/// de bindings e atribuindo as teclas padrão para cada ação.
function initialize_input(){
	global.input_bindings = array_create(InputAction.COUNT, -1);
	reset_input_bindings();
}

/// @function reset_input_bindings()
/// @description Restaura as teclas padrão associadas às ações
/// disponíveis para o usuário.
function reset_input_bindings(){
	global.input_bindings[InputAction.MOVE_RIGHT] = ord("D");
    global.input_bindings[InputAction.MOVE_LEFT]  = ord("A");
	global.input_bindings[InputAction.MOVE_DOWN]  = ord("S");
    global.input_bindings[InputAction.JUMP]       = vk_space;
}

#endregion

#region // Funções para detectar inputs

/// @function input_check(_action)
/// @description Verifica se a tecla associada à ação está pressionada.
/// @param {Real} _action Identificador da ação.
/// @returns {Bool} Indica se a ação está pressionada.
function input_check(_action) {
    return keyboard_check(global.input_bindings[_action]);
}


/// @function input_check_pressed(_action)
/// @description Verifica se a tecla associada à ação foi
/// pressionada no frame atual.
/// @param {Real} _action Identificador da ação.
/// @returns {Bool} Indica se a ação foi pressionada.
function input_check_pressed(_action) {
    return keyboard_check_pressed(global.input_bindings[_action]);
}


/// @function input_check_released(_action)
/// @description Verifica se a tecla associada à ação foi
/// liberada no frame atual.
/// @param {Real} _action Identificador da ação.
/// @returns {Bool} Indica se a ação foi liberada.
function input_check_released(_action) {
    return keyboard_check_released(global.input_bindings[_action]);
}

#endregion

initialize_input();