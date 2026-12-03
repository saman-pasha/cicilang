// __INCLUDE_LEVEL__ and __BASE_FILE__ through three of the program's own headers in C++, each read in a run of its own (1.6.101):
// 1, 2 and 3, as clang++ has them, the file compiled in each, and 0 here
#include <cstdio>
#include <cstring>
#include "ownlvcpp.h"
int main() {
  std::printf("%d %d %d %d %d\n", lvc1, lvc2, lvc3, __INCLUDE_LEVEL__,
              std::strcmp(basec1, __FILE__) == 0 && std::strcmp(basec2, __FILE__) == 0 && std::strcmp(basec3, __FILE__) == 0);
  return 0;
}
