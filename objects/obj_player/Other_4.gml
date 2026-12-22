if (variable_global_exists("spawn_x") && global.spawn_x != undefined) {
    x = global.spawn_x;
    y = global.spawn_y;
    global.spawn_x = undefined;
}