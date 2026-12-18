/* an error that ends the lowering, strtol with no <stdlib.h>: a body that ends before it says its end's word before it, and the
   words in code that no path reaches of the body that holds it are said after it, at that body's end (1.6.173), for the driver
   gate */
int before(int a) { int b[2]; if (0) b[3] = 1; if (a) return 1; }
int main(int argc, char **argv) {
  int a[3];
  if (0) a[5] = 1;
  return (int)strtol(argv[0], 0, 10);
}
