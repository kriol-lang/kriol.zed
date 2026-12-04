const statements = require('./rules/statements');
const expressions = require('./rules/expressions');
const literals = require('./rules/literals');

module.exports = grammar({
  name: 'kriol',

  extras: ($) => [/\s/, $.line_comment, $.block_comment],

  word: ($) => $.identifier,

  supertypes: ($) => [$._statement, $._expression],

  rules: {
    ...statements,
    ...expressions,
    ...literals,
  },
});
