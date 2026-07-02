import 'package:aula_rotas/core/models/produto_model.dart';
import 'package:aula_rotas/features/home/home_page.dart';
import 'package:aula_rotas/features/perfil/perfil_page.dart';
import 'package:aula_rotas/features/produto/produto_page.dart';
import 'package:go_router/go_router.dart';

final GoRouter routes = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (context, state) => const HomePage()),
    GoRoute(path: '/perfil', builder: (context, state) => const PerfilPage()),
    GoRoute(
      path: '/pruduto:id',
      builder: (context, state) {
        final produto = state.extra as ProdutoModel;
        return ProdutoPage(produto: produto);
      },
    ),
  ],
);
