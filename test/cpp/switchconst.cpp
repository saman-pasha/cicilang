// switchconst.cpp -- test/c/switchconst.c's twin: a switch's constant condition that no case matches, in clang++'s words (1.6.183)
const int n = 3;
enum E { A, B };
int f(int x) {
  switch (0) { }
  switch (0) { case 1: break; default: break; }
  switch (2) { case 0 ... 1: break; }
  switch (2) { case 0 ... 3: break; }
  switch (1 + 1) { case 1: break; }
  switch (n) { case 1: break; }
  switch (A) { case B: break; }
  switch ((char)300) { case 1: break; }
  switch (-1) { case 1: break; }
  switch (5u) { case 1: break; }
  switch (sizeof(int)) { case 1: break; }
  switch (x) { case 1: break; }
  switch (0) case 1: x++;
  return x;
}
enum E3 { A3, B3, C3 };
int f3(enum E3 e) {
  switch (A3) { case B3: break; case 5: break; }
  switch (A3) { case A3: break; case 5: break; }
  switch ((enum E3)0) { case B3: break; }
  switch ((enum E3)0) { case A3: break; }
  switch (e) { case A3: break; }
  return 0;
}
