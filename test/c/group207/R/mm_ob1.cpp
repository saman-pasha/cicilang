#include <__format/unicode.h>
#include <__format/escaped_output_table.h>
#include <cstdio>
int main() { std::printf("%d %d %d\n", std::__escaped_output_table::__needs_escape(U'a'), std::__escaped_output_table::__needs_escape(U'\n'), std::__escaped_output_table::__needs_escape(U'x'));
  std::printf("%d %d\n", (int)std::__extended_grapheme_custer_property_boundary::__get_property(U'a'), (int)std::__extended_grapheme_custer_property_boundary::__get_property(U'\n')); }
