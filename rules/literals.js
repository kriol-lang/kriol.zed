module.exports = {
  string: ($) => choice(
    seq(
      '"',
      repeat(choice(alias(token.immediate(prec(1, /[^"\\\n]+/)), $.string_content), $.escape_sequence)),
      token.immediate('"'),
    ),
    seq(
      '\'',
      repeat(choice(alias(token.immediate(prec(1, /[^'\\\n]+/)), $.string_content), $.escape_sequence)),
      token.immediate('\''),
    ),
  ),

  fstring: ($) => choice(
    seq(
      'f"',
      repeat(choice(
        alias(token.immediate(prec(1, /[^"{\\\n]+/)), $.string_content),
        $.escape_sequence,
        $.interpolation,
      )),
      token.immediate('"'),
    ),
    seq(
      'f\'',
      repeat(choice(
        alias(token.immediate(prec(1, /[^'{\\\n]+/)), $.string_content),
        $.escape_sequence,
        $.interpolation,
      )),
      token.immediate('\''),
    ),
  ),

  interpolation: ($) => seq(token.immediate('{'), $._expression, '}'),

  escape_sequence: (_) => token.immediate(/\\(.|\r?\n)/),

  integer: (_) => /[0-9]+/,

  float: (_) => /[0-9]+\.[0-9]+/,

  boolean: (_) => choice('sin', 'nau'),

  identifier: (_) => /[a-z_][a-zA-Z0-9_]*/,

  type_identifier: (_) => /[A-Z][a-zA-Z0-9_]*/,

  line_comment: (_) => token(seq('//', /[^\n]*/)),

  block_comment: (_) => token(seq('/*', /[^*]*\*+([^/*][^*]*\*+)*/, '/')),
};
