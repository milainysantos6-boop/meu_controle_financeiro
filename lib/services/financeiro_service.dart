
import '../models/movimentacao.dart';

class FinanceiroService {
  final List<Movimentacao> _movimentacoes = [];
  int _proximoId = 1;

  List<Movimentacao> get movimentacoes =>
      List.unmodifiable(_movimentacoes);

  void cadastrarMovimentacao({
    required String descricao,
    required double valor,
    required String tipo,
    required String categoria,
  }) {
    if (descricao.trim().isEmpty) {
      throw Exception('A descrição não pode ficar vazia.');
    }

    if (categoria.trim().isEmpty) {
      throw Exception('A categoria não pode ficar vazia.');
    }

    if (!valor.isFinite || valor <= 0) {
      throw Exception('O valor deve ser positivo e válido.');
    }

    if (tipo != 'receita' && tipo != 'despesa') {
      throw Exception('Tipo de movimentação inválido.');
    }

    final movimentacao = Movimentacao(
      id: _proximoId,
      descricao: descricao.trim(),
      valor: valor,
      tipo: tipo,
      categoria: categoria.trim(),
    );

    _movimentacoes.add(movimentacao);
    _proximoId++;
  }

  List<Movimentacao> listarMovimentacoes() {
    return List.unmodifiable(_movimentacoes);
  }

  List<Movimentacao> filtrarPorTipo(String tipo) {
    return _movimentacoes
        .where((m) => m.tipo == tipo)
        .toList();
  }

  List<Movimentacao> filtrarPorCategoria(String categoria) {
    return _movimentacoes
        .where((m) =>
            m.categoria.toLowerCase() ==
            categoria.toLowerCase())
        .toList();
  }

  bool removerMovimentacao(int id) {
    final indice = _movimentacoes.indexWhere(
      (m) => m.id == id,
    );

    if (indice == -1) return false;

    _movimentacoes.removeAt(indice);
    return true;
  }

  double calcularReceitas() {
    return _movimentacoes
        .where((m) => m.tipo == 'receita')
        .fold(0.0, (total, m) => total + m.valor);
  }

  double calcularDespesas() {
    return _movimentacoes
        .where((m) => m.tipo == 'despesa')
        .fold(0.0, (total, m) => total + m.valor);
  }

  Map<String, double> gastosPorCategoria() {
    final Map<String, double> gastos = {};

    for (var movimentacao in _movimentacoes) {
      if (movimentacao.tipo == 'despesa') {
        final original =
            movimentacao.categoria.trim().toLowerCase();

        final categoria = original.isEmpty
            ? original
            : original[0].toUpperCase() + original.substring(1);

        gastos[categoria] =
            (gastos[categoria] ?? 0) + movimentacao.valor;
      }
    }

    return gastos;
  }

  Future<Map<String, dynamic>> resumoFinanceiro() async {
    await Future.delayed(const Duration(seconds: 2));

    final receitas = calcularReceitas();
    final despesas = calcularDespesas();

    return {
      'receitas': receitas,
      'despesas': despesas,
      'saldo': receitas - despesas,
      'categorias': gastosPorCategoria(),
    };
  }
}
