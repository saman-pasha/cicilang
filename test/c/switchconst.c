/* switchconst.c -- a switch's constant condition that no case and no range matches, of no default, and the forms that match or
   have one: clang's `no case matching constant switch condition', and no enumeration's word beside such a condition (1.6.183) */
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
int su(void) {
  switch (-1u) { case 1: break; }
  switch ((unsigned char)-2) { case 1: break; }
  switch (-1ul) { case 1: break; }
  switch (18446744073709551615ul) { case -1: break; }
  switch (-2ul) { case -1: break; }
  return 0;
}
int s1(void) { switch (2147483647 + 1) { case 1: break; } return 0; }
int s2(void) { switch (4294967295u + 1u) { case 0: break; } return 0; }
int s3(void) { switch (4294967295u + 2u) { case 0: break; } return 0; }
