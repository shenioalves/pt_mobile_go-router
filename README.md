# Guia de Rotas no Flutter: Do Nativo ao GoRouter

Neste guia, vamos explorar como funciona a navegação e o roteamento no Flutter. Abordaremos as formas nativas (navegação anônima e nomeada) e também a biblioteca mais recomendada atualmente: o `go_router`. Vamos ver como passar dados (especialmente usando Models) e as vantagens e desvantagens de cada abordagem.

---

## 1. Rotas Nativas Anônimas (Navigator 1.0)

É a forma mais básica. Você não dá um nome para a rota, mas constrói a tela diretamente no momento de navegar.

### 1.1 Como Fazer
```dart
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const SegundaTela()),
);
```

### 1.2 Passando Dados (com Model)
Como a tela é construída no momento da navegação, passamos o modelo diretamente no construtor da tela destino.

**Envio:**
```dart
final meuProduto = ProdutoModel(id: '1', name: 'Tênis', price: 200.0);

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => ProdutoPage(produto: meuProduto),
  ),
);
```

**Recebimento (`ProdutoPage`):**
```dart
class ProdutoPage extends StatelessWidget {
  final ProdutoModel produto;
  const ProdutoPage({super.key, required this.produto});
  // ...
}
```

### 1.3 Vantagens e Desvantagens
**Vantagens:**
- Muito simples de usar para apps pequenos.
- A passagem de objetos complexos (Models fortemente tipados) é trivial e segura via construtor.
- Nenhuma configuração prévia é necessária no `MaterialApp`.

**Desvantagens:**
- Sem URLs, o que quebra totalmente o suporte na Web (deep linking e navegação por URL não funcionam).
- O código de navegação fica espalhado pelo app.
- Fica muito difícil gerenciar rotas aninhadas e controle de acesso (ex: se não estiver logado, redirecionar).

---

## 2. Rotas Nomeadas Nativas

Ao invés de passar a classe da tela toda vez, você define "nomes" (strings) para as rotas no seu `MaterialApp`.

### 2.1 Como Fazer
Configuração no `main.dart`:
```dart
MaterialApp(
  initialRoute: '/',
  routes: {
    '/': (context) => const HomeScreen(),
    '/detalhes': (context) => const DetalhesScreen(),
  },
);
```
Navegação:
```dart
Navigator.pushNamed(context, '/detalhes');
```

### 2.2 Passando Dados (com Model)
Os dados são passados usando o parâmetro `arguments`.

**Envio:**
```dart
final meuProduto = ProdutoModel(id: '1', name: 'Tênis', price: 200.0);

Navigator.pushNamed(
  context,
  '/detalhes',
  arguments: meuProduto,
);
```

**Recebimento (`DetalhesScreen`):**
```dart
@override
Widget build(BuildContext context) {
  // Precisamos fazer o cast dos argumentos para o tipo do nosso Model
  final produto = ModalRoute.of(context)!.settings.arguments as ProdutoModel;
  
  return Scaffold(
    title: Text(produto.name),
  );
}
```

### 2.3 Vantagens e Desvantagens
**Vantagens:**
- Mais organizado que as rotas anônimas, você tem um mapa de rotas centralizado no início do app.
- Facilita alterar as rotas sem buscar em todos os arquivos.

**Desvantagens:**
- Recuperar os dados exige casting explícito (`as ProdutoModel`), o que pode causar exceções em tempo de execução se for passado o tipo errado.
- Limitações sérias na Web e com Deep Links dinâmicos (não suporta bem URLs dinâmicas do tipo `/produto/123`).
- Requer que todas as rotas estáticas fiquem no arquivo principal.

---

## 3. GoRouter (Recomendação Oficial)

O `go_router` é a biblioteca oficial e recomendada pelo Flutter que simplifica o complexo sistema Navigator 2.0. Baseada em rotas declarativas e com total suporte a URLs.

### 3.1 Instalação
```bash
flutter pub add go_router
```

### 3.2 Como Fazer
Substitua `MaterialApp` por `MaterialApp.router` e defina as rotas.

```dart
final GoRouter _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/produto',
      builder: (context, state) {
        // Recebendo dados extras pelo state.extra
        final produto = state.extra as ProdutoModel;
        return ProdutoPage(produto: produto);
      },
    ),
  ],
);

MaterialApp.router(
  routerConfig: _router,
);
```

### 3.3 Passando Dados (com Model)
Existem diferentes formas de passar dados no GoRouter: Path Parameters (`/produto/123`), Query Parameters (`/busca?q=abc`), ou passando o Model complexo via parâmetro `extra`.

**Envio (via `extra`):**
Usamos o parâmetro `extra` para passar objetos complexos como Models sem colocá-los explicitamente na URL.
```dart
final meuProduto = ProdutoModel(id: '1', name: 'Tênis', price: 200.0);

// context.push cria uma pilha, permitindo o botão voltar nativo
context.push('/produto', extra: meuProduto); 
```

**Dica:** Ao contrário do `push`, o método `go` substitui a localização atual. Quando for passar um objeto complexo como um model para detalhamento e precisar voltar para a tela anterior, é mais recomendado usar o `context.push()`.

### 3.4 Vantagens e Desvantagens
**Vantagens:**
- **Excelente suporte para a Web:** Transforma suas rotas diretamente em URLs do navegador.
- **Deep Links nativos:** Fáceis de configurar usando Path parameters.
- **Rotas aninhadas e abas:** Possui recursos avançados e prontos como `ShellRoute` que facilitam criar navegações do tipo "Bottom Navigation Bar" mantendo o estado das páginas.
- **Redirects dinâmicos:** Perfeito para proteção de rotas. Você consegue checar um estado (ex: de Login) e o GoRouter redireciona para a tela de autenticação sozinho antes do usuário entrar.

**Desvantagens:**
- Curva de aprendizado inicial maior comparado ao Navigator 1.0.
- **Cuidado com a Web:** Passar Models e dados complexos via `extra` funciona perfeitamente dentro do aplicativo (mobile). Mas, se o usuário recarregar a página do navegador web diretamente ou entrar no app via Deep Link, o objeto `extra` virá `null` (porque não foi persistido na URL).
  - *Solução na Web/DeepLinks*: Para não ter problemas, a melhor prática é passar apenas o `id` pela rota (`/produto/123`) e a tela de destino é que se encarrega de buscar/filtrar o `ProdutoModel` correspondente na memória/banco/API.

---

## Resumo Comparativo: Passagem de Objetos (Models)

| Abordagem | Como passar o Model? | Tipagem Forte | Seguro para Web/DeepLinks direto? |
|-----------|----------------------|----------------|----------------------------------|
| **Anônima** | Pelo construtor (`Tela(modelo: meuMod)`) | Sim | Não (Não possui URL) |
| **Nomeada** | `arguments` do `Navigator.pushNamed` | Não (Precisa de Cast explícito) | Não |
| **GoRouter**| `extra` do `context.push` | Não (No Builder requer Cast) | Requer cuidado (Em Deep Links direto / F5 o `extra` se perde. Prefira usar ID na URL nestes casos) |
