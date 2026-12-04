const { PRIMITIVE_TYPES, commaSep } = require('./helpers');

module.exports = {
  source_file: ($) => repeat($._statement),

  _statement: ($) => choice(
    $.function_declaration,
    $.molda_declaration,
    $.import_statement,
    $.variable_declaration,
    $.expression_statement,
    $.block,
    $.if_statement,
    $.for_statement,
    $.while_statement,
    $.spia_statement,
    $.break_statement,
    $.continue_statement,
    $.return_statement,
    $.throw_statement,
    $.empty_statement,
  ),

  empty_statement: (_) => ';',

  import_statement: ($) => seq('inpristan', field('path', $.string)),

  function_declaration: ($) => seq(
    'fn',
    field('name', $.identifier),
    field('parameters', $.parameter_list),
    optional(field('return_type', $._type_with_dims)),
    optional(seq(':', field('error_type', $.type_identifier))),
    field('body', $.block),
  ),

  parameter_list: ($) => seq('(', commaSep($.parameter), ')'),

  parameter: ($) => seq(
    field('type', $._type_with_dims),
    field('name', $.identifier),
  ),

  molda_declaration: ($) => seq(
    'molda',
    field('name', choice($.type_identifier, $.identifier)),
    field('body', $.field_declaration_list),
  ),

  field_declaration_list: ($) => seq('{', repeat($.field_declaration), '}'),

  field_declaration: ($) => seq(
    field('type', $._type_with_dims),
    field('name', $.identifier),
    ';',
  ),

  _type: ($) => choice($.primitive_type, $.type_identifier),

  _type_with_dims: ($) => choice($._type, $.array_type),

  array_type: ($) => seq(field('element', $._type), $.array_dimensions),

  array_dimensions: ($) => repeat1(seq('[', $.integer, ']')),

  primitive_type: (_) => choice(...PRIMITIVE_TYPES),

  _variable_declarator: ($) => seq(
    field('type', $._type_with_dims),
    field('name', $.identifier),
    '=',
    field('value', $._initializer),
  ),

  variable_declaration: ($) => seq($._variable_declarator, ';'),

  _initializer: ($) => choice($._expression, $.array_literal, $.repeat_literal),

  expression_statement: ($) => seq($._expression, ';'),

  block: ($) => seq('{', repeat($._statement), '}'),

  if_statement: ($) => prec.right(seq(
    'si',
    choice(
      seq(
        optional(field('initializer', $.condition_initializer)),
        field('condition', $._expression),
      ),
      seq(
        '(',
        field('initializer', $.condition_initializer),
        field('condition', $._expression),
        ')',
      ),
    ),
    field('consequence', $.block),
    optional(field('alternative', $.else_clause)),
  )),

  condition_initializer: ($) => seq($._variable_declarator, ';'),

  else_clause: ($) => seq('sinon', choice($.block, $.if_statement)),

  for_statement: ($) => seq(
    'pa',
    choice(
      $._for_header,
      seq('(', $._for_header, ')'),
    ),
    field('body', $.block),
  ),

  _for_header: ($) => seq(
    field('initializer', choice($.for_initializer, $._expression)),
    ';',
    field('condition', $._expression),
    optional(seq(';', field('update', $._expression))),
  ),

  for_initializer: ($) => $._variable_declarator,

  while_statement: ($) => seq(
    'nkuantu',
    field('condition', $._expression),
    field('body', $.block),
  ),

  spia_statement: ($) => seq(
    'spia',
    field('body', $.block),
    choice(
      seq($.oops_clause, optional($.sempri_clause)),
      $.sempri_clause,
    ),
  ),

  oops_clause: ($) => seq(
    'oops',
    choice(
      field('error', $.identifier),
      seq('(', field('error', $.identifier), ')'),
    ),
    field('body', $.block),
  ),

  sempri_clause: ($) => seq('sempri', field('body', $.block)),

  break_statement: (_) => seq('kebra', ';'),

  continue_statement: (_) => seq('kontinua', ';'),

  return_statement: ($) => seq(
    'divolvi',
    optional(choice($._expression, $.array_literal, $.repeat_literal)),
    ';',
  ),

  throw_statement: ($) => seq('lansa', $._expression, ';'),
};
