#include <unistd.h>
#include <stdio.h>
#include <string.h>
#include <stddef.h>
typedef size_t mysz;
typedef int fd_t;
ssize_t write(fd_t fd, const void *p, mysz n);
int close(int fd);
extern "C" int mine(mysz n);
int mine(unsigned long n) { return (int)n; }
enum class C { A };
int close(C) { return 77; }
char *strcpy(char *d, const char *s);
int main() { char b[4]; write(1, "ab\n", 3); printf("%d %d %d %s\n", close(99), mine(4), close(C::A), strcpy(b, "xy")); }
