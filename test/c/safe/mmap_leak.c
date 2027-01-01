/* mmap_leak.c -- mmap's memory, tested against MAP_FAILED, never given to munmap (1.6.97): refused at the return */
#include <sys/mman.h>
int main(void) {
  char *p = mmap(0, 4096, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
  if (p == MAP_FAILED) return 1;
  p[0] = 7;
  return p[0];
}
