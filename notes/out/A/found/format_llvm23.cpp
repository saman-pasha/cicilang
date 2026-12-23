#include <cstdio>
#include <format>
int main() { std::__unicode::__extended_grapheme_cluster_break b(U'a'); std::printf("%d\n", (int)b(U'b')); }
