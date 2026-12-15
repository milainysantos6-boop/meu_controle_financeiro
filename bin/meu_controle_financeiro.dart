
import 'dart:io';
import 'dart:convert';

import 'package:meu_controle_financeiro/services/financeiro_service.dart';

final financeiro = FinanceiroService();

String formatarDinheiro(double valor) {
  return 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
}

String lerTexto(String mensagem) {
  stdout.write(mensagem);
  return stdin.readLineSync(encoding: utf8)?.trim() ?? '';
}

// Cadastrar receita ou despesa
void cadastrarMovimentacao() {
  print('\n========== NOVA MOVIMENTAÇÃO ==========');
  print('1 - Receita');
  print('2 - Despesa');

  final opcao = lerTexto('Escolha o tipo: ');

  String tipo;

  if (opcao == '1') {
    tipo = 'receita';
  } else if (opcao == '2') {
    tipo = 'despesa';
  } else {
    print('Opção inválida!');
    return;
  }

  final descricao = lerTexto('Descrição: ');

  if (descricao.trim().isEmpty) {
    print('\nErro ao cadastrar: A descrição não pode ficar vazia.');
    return;
  }

  final valorTexto = lerTexto('Valor (R\$): ').replaceAll(',', '.');

  double valor;

  try {
    valor = double.parse(valorTexto);
  } catch (e) {
    print('\nErro ao cadastrar: Digite um valor numérico válido.');
    return;
  }

  final categoria = lerTexto('Categoria: ');

  if (categoria.trim().isEmpty) {
    print('\nErro ao cadastrar: A categoria não pode ficar vazia.');
    return;
  }

  try {
    financeiro.cadastrarMovimentacao(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );

    print('\nMovimentação cadastrada com sucesso!');
  } catch (e) {
    print('\nErro ao cadastrar: $e');
  }
}

// Consultar todas as movimentações
void consultarMovimentacoes() {
  print('\n========== MOVIMENTAÇÕES ==========');

  final lista = financeiro.listarMovimentacoes();

  if (lista.isEmpty) {
    print('Nenhuma movimentação cadastrada.');
    return;
  }

  for (var movimentacao in lista) {
    print('''
ID: ${movimentacao.id}
Descrição: ${movimentacao.descricao}
Valor: ${formatarDinheiro(movimentacao.valor)}
Tipo: ${movimentacao.tipo}
Categoria: ${movimentacao.categoria}
------------------------------------''');
  }
}

// Filtrar movimentações
void filtrarMovimentacoes() {
  print('\n========== FILTRAR MOVIMENTAÇÕES ==========');
  print('1 - Filtrar por tipo');
  print('2 - Filtrar por categoria');

  final opcao = lerTexto('Escolha uma opção: ');

  if (opcao == '1') {
    print('\n1 - Receita');
    print('2 - Despesa');

    final tipoOpcao = lerTexto('Tipo: ');

    String tipo;

    if (tipoOpcao == '1') {
      tipo = 'receita';
    } else if (tipoOpcao == '2') {
      tipo = 'despesa';
    } else {
      print('Opção inválida!');
      return;
    }

    final resultado = financeiro.filtrarPorTipo(tipo);

    if (resultado.isEmpty) {
      print('Nenhuma movimentação encontrada.');
    }

    for (var m in resultado) {
      print('${m.id} - ${m.descricao} - ${formatarDinheiro(m.valor)}');
    }

  } else if (opcao == '2') {
    final categoria = lerTexto('Digite a categoria: ');

    if (categoria.isEmpty) {
      print('A categoria não pode ficar vazia.');
      return;
    }

    final resultado = financeiro.filtrarPorCategoria(categoria);

    if (resultado.isEmpty) {
      print('Nenhuma movimentação encontrada.');
    }

    for (var m in resultado) {
      print('${m.id} - ${m.descricao} - ${formatarDinheiro(m.valor)} - ${m.tipo}');
    }

  } else {
    print('Opção inválida!');
  }
}

// Remover movimentação
void removerMovimentacao() {
  print('\n========== REMOVER MOVIMENTAÇÃO ==========');

  final textoId = lerTexto('Digite o ID da movimentação: ');
  final id = int.tryParse(textoId);

  if (id == null || id <= 0) {
    print('Identificador inválido!');
    return;
  }

  final removida = financeiro.removerMovimentacao(id);

  if (removida) {
    print('Movimentação removida com sucesso!');
  } else {
    print('Nenhuma movimentação encontrada com esse ID.');
  }
}

// Consultar resumo financeiro
Future<void> consultarResumo() async {
  print('\nCarregando resumo financeiro...');
  print('Aguarde um momento...');

  try {
    final resumo = await financeiro.resumoFinanceiro();

    print('\n========== RESUMO FINANCEIRO ==========');
    print('Total de receitas: ${formatarDinheiro(resumo['receitas'])}');
    print('Total de despesas: ${formatarDinheiro(resumo['despesas'])}');
    print('Saldo disponível: ${formatarDinheiro(resumo['saldo'])}');

    print('\n========== GASTOS POR CATEGORIA ==========');

    final categorias = resumo['categorias'] as Map<String, double>;

    if (categorias.isEmpty) {
      print('Nenhuma despesa cadastrada.');
    } else {
      categorias.forEach((categoria, valor) {
        print('$categoria: ${formatarDinheiro(valor)}');
      });
    }

  } catch (e) {
    print('Erro ao consultar resumo: $e');
  }
}

// Menu principal
Future<void> main() async {
  stdout.encoding = utf8;

  print('''
========================================
          MEU CONTROLE FINANCEIRO
========================================
Bem-vindo(a)!
Organize suas receitas e despesas.
''');

  bool executando = true;

  while (executando) {
    print('''
=============== MENU PRINCIPAL ===============
1 - Cadastrar movimentação
2 - Consultar movimentações
3 - Filtrar movimentações
4 - Remover movimentação
5 - Consultar resumo financeiro
6 - Sair
================================================
''');

    final opcao = lerTexto('Digite sua opção: ');

    try {
      switch (opcao) {
        case '1':
          cadastrarMovimentacao();
          break;

        case '2':
          consultarMovimentacoes();
          break;

        case '3':
          filtrarMovimentacoes();
          break;

        case '4':
          removerMovimentacao();
          break;

        case '5':
          await consultarResumo();
          break;

        case '6':
          print('\nObrigado por utilizar o Meu Controle Financeiro!');
          executando = false;
          break;

        default:
          print('\nOpção inválida! Tente novamente.');
      }
    } catch (e) {
      print('Ocorreu um erro: $e');
    }
  }
}
