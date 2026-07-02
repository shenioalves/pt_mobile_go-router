import 'package:aula_rotas/core/models/produto_model.dart';
import 'package:flutter/material.dart';

final List<ProdutoModel> produtoList = [
  ProdutoModel(
    id: '1',
    name: 'Tênis Urbano Clássico',
    price: 299.90,
    icon: Icons.directions_run,
  ),
  ProdutoModel(
    id: '2',
    name: 'Câmera Retrô 35mm',
    price: 850.00,
    icon: Icons.camera_alt,
  ),
  ProdutoModel(
    id: '3',
    name: 'Fones Bluetooth Premium',
    price: 499.99,
    icon: Icons.headphones,
  ),
  ProdutoModel(
    id: '4',
    name: 'Smart Watch S9',
    price: 750.00,
    icon: Icons.watch,
  ),
];
