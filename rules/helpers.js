const PREC = {
  assign: 1,
  or: 2,
  and: 3,
  equality: 4,
  relational: 5,
  bit_or: 6,
  bit_xor: 7,
  bit_and: 8,
  additive: 9,
  multiplicative: 10,
  unary: 11,
  postfix: 12,
};

const PRIMITIVE_TYPES = [
  'num', 'int', 'bool', 'textu',
  'i8', 'i16', 'i32', 'i64', 'u8', 'u16', 'u32', 'u64',
  'f32', 'f64', 'isize', 'usize',
];

const commaSep1 = (rule) => seq(rule, repeat(seq(',', rule)));
const commaSep = (rule) => optional(commaSep1(rule));

module.exports = { PREC, PRIMITIVE_TYPES, commaSep, commaSep1 };
