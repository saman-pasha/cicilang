// the text that a value class of the library answers over nothing of the program's: no new memory
#include <cstdio>
#include <cstring>
#include <source_location>
static int same(const std::source_location &l = std::source_location::current()) { return std::strcmp(l.function_name(), "") != 0; }
int main() { const char *f = std::source_location::current().file_name(); auto here = std::source_location::current(); const char *g = here.file_name(); std::printf("%d %d\n", std::strcmp(f, g), same()); return 0; }
