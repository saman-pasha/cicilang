#include <system_error>
#include <cstdio>
int main() { std::error_code ec; std::printf("%d %d\n", ec.value(), (bool)ec); return 0; }
