const { PREC, commaSep, commaSep1 } = require('./helpers');

module.exports = {
  _expression: ($) => choice(
    $.assignment_expression,
    $.binary_expression,
    $.unary_expression,
    $.spia_expression,
    $.cast_expression,
    $.call_expression,
    $.index_expression,
    $.field_expression,
    $.scoped_identifier,
    $.scoped_call,
    $.record_literal,
    $.typed_array_literal,
    $.parenthesized_expression,
    $.identifier,
    $.integer,
    $.float,
    $.boolean,
    $.string,
    $.fstring,
  ),

  assignment_expression: ($) => prec.right(PREC.assign, seq(
    field('left', $._expression),
    field('operator', choice('=', '+=', '-=', '*=', '/=', '%=', '&=', '|=', '^=')),
    field('right', choice($._expression, $.array_literal, $.repeat_literal)),
  )),

  binary_expression: ($) => {
    const table = [
      [PREC.or, '||'],
      [PREC.and, '&&'],
      [PREC.equality, choice('==', '!=')],
      [PREC.relational, choice('<', '>', '<=', '>=')],
      [PREC.bit_or, '|'],
      [PREC.bit_xor, '^'],
      [PREC.bit_and, '&'],
      [PREC.additive, choice('+', '-')],
      [PREC.multiplicative, choice('*', '/', '%')],
    ];
    return choice(...table.map(([precedence, operator]) => prec.left(precedence, seq(
      field('left', $._expression),
      field('operator', operator),
      field('right', $._expression),
    ))));
  },

  unary_expression: ($) => prec(PREC.unary, seq(
    field('operator', choice('!', '-', '~')),
    field('argument', $._expression),
  )),

  spia_expression: ($) => prec(PREC.unary, seq('spia', field('argument', $._expression))),

  cast_expression: ($) => prec(PREC.unary, seq(
    '(',
    field('type', $._type),
    ')',
    field('value', $._expression),
  )),

  call_expression: ($) => prec(PREC.postfix, seq(
    field('function', $._expression),
    field('arguments', $.argument_list),
  )),

  argument_list: ($) => seq(
    '(',
    commaSep(choice($._expression, $.array_literal, $.repeat_literal)),
    ')',
  ),

  index_expression: ($) => prec(PREC.postfix, seq(
    field('value', $._expression),
    '[',
    field('index', $._expression),
    ']',
  )),

  field_expression: ($) => prec(PREC.postfix, seq(
    field('value', $._expression),
    '.',
    field('field', $.identifier),
  )),

  scoped_identifier: ($) => prec(PREC.postfix, seq(
    field('path', $._expression),
    '::',
    field('name', $.identifier),
  )),

  scoped_call: ($) => prec(PREC.postfix, seq(
    field('type', $.primitive_type),
    '::',
    field('name', $.identifier),
    field('arguments', $.argument_list),
  )),

  record_literal: ($) => prec(PREC.postfix, seq(
    field('type', $.type_identifier),
    '{',
    commaSep($.field_initializer),
    '}',
  )),

  field_initializer: ($) => seq(
    field('name', $.identifier),
    '=',
    field('value', $._initializer),
  ),

  typed_array_literal: ($) => seq(
    '(',
    field('type', $._type),
    '[',
    ']',
    ')',
    field('value', $.array_literal),
  ),

  array_literal: ($) => seq(
    '[',
    commaSep1(choice($._expression, $.array_literal, $.repeat_literal)),
    ']',
  ),

  repeat_literal: ($) => seq(
    '[',
    field('value', choice($._expression, $.array_literal, $.repeat_literal)),
    ';',
    field('count', $.integer),
    ']',
  ),

  parenthesized_expression: ($) => seq('(', $._expression, ')'),
};
