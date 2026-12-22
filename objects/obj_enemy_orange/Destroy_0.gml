// morreu: solta de 1 a 3 gomos, saindo do centro do corpo
repeat (irandom_range(1, 3)) {
    instance_create_layer(x, y - 8, layer, obj_item_orange_segment);
}
