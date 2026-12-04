(identifier) @variable

(type_identifier) @type

(primitive_type) @type.builtin

((type_identifier) @type.builtin
  (#eq? @type.builtin "Erru"))

(parameter
  name: (identifier) @variable.parameter)

(field_declaration
  name: (identifier) @property)

(field_initializer
  name: (identifier) @property)

(field_expression
  field: (identifier) @property)

(function_declaration
  name: (identifier) @function)

(call_expression
  function: (identifier) @function)

(call_expression
  function: (field_expression
    field: (identifier) @function.method))

(scoped_call
  name: (identifier) @function)

(scoped_identifier
  name: (identifier) @function)

((call_expression
  function: (identifier) @function.builtin)
  (#any-of? @function.builtin "mostra" "mostraln" "mostran" "toma" "sai" "konfirma" "paniku"))

(molda_declaration
  name: (_) @type)

(oops_clause
  error: (identifier) @variable.parameter)

[
  "fn"
  "molda"
] @keyword

"inpristan" @keyword.import

[
  "si"
  "sinon"
] @keyword.conditional

[
  "pa"
  "nkuantu"
  "kebra"
  "kontinua"
] @keyword.repeat

"divolvi" @keyword.return

[
  "lansa"
  "spia"
  "oops"
  "sempri"
] @keyword.exception

(boolean) @boolean

(integer) @number

(float) @number

[
  (string)
  (fstring)
] @string

(escape_sequence) @string.escape

(interpolation
  "{" @punctuation.special
  "}" @punctuation.special)

[
  (line_comment)
  (block_comment)
] @comment

[
  "="
  "+="
  "-="
  "*="
  "/="
  "%="
  "&="
  "|="
  "^="
  "=="
  "!="
  "<"
  ">"
  "<="
  ">="
  "&&"
  "||"
  "+"
  "-"
  "*"
  "/"
  "%"
  "&"
  "|"
  "^"
  "~"
  "!"
] @operator

[
  "."
  ","
  ";"
  ":"
  "::"
] @punctuation.delimiter

[
  "("
  ")"
  "["
  "]"
  "{"
  "}"
] @punctuation.bracket
