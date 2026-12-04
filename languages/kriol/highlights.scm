(identifier) @variable

(type_identifier) @type

(type
  [
    "num"
    "int"
    "bool"
    "textu"
    "i8"
    "i16"
    "i32"
    "i64"
    "u8"
    "u16"
    "u32"
    "u64"
    "f32"
    "f64"
    "isize"
    "usize"
  ] @type.builtin)

(if_variable_declaration_initializer
  type: _ @type.builtin)

(qualified_access_expression
  qualifier: [
    "num"
    "int"
    "bool"
    "textu"
    "i8"
    "i16"
    "i32"
    "i64"
    "u8"
    "u16"
    "u32"
    "u64"
    "f32"
    "f64"
    "isize"
    "usize"
  ] @type.builtin)

((type_identifier) @type.builtin
  (#eq? @type.builtin "Erru"))

(parameter
  name: (identifier) @variable.parameter)

(catch_clause
  parameter: (identifier) @variable.parameter)

(molda_field_declaration
  declarator: (identifier) @property)

(record_field_initializer
  name: (identifier) @property)

(member_access_expression
  member: (identifier) @property)

(function_declaration
  name: (identifier) @function)

(call_expression
  function: (identifier) @function)

(call_expression
  function: (member_access_expression
    member: (identifier) @function.method))

(call_expression
  function: (qualified_access_expression
    member: (identifier) @function))

((call_expression
  function: (identifier) @function.builtin)
  (#any-of? @function.builtin "mostra" "mostraln" "mostran" "toma" "sai" "konfirma" "paniku"))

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

[
  (integer)
  (float)
] @number

(string) @string

(fstring
  [
    "f\""
    "f'"
    "\""
    "'"
  ] @string)

[
  (fstring_text_double)
  (fstring_text_single)
] @string

(interpolation
  "{" @punctuation.special
  "}" @punctuation.special)

(comment) @comment

[
  "="
  "+"
  "-"
  "*"
  "/"
  "%"
  "&"
  "|"
  "^"
  "~"
  "=="
  "!="
  "<"
  "<="
  ">"
  ">="
  "&&"
  "||"
  "!"
] @operator

(assignment_operator) @operator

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
