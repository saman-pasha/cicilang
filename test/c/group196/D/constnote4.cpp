// case values and ranges that are no constants in C++ (1.6.196)
int n;
int f(int x) {
  switch (x) { case n: return 1; }
  switch (x) { case 1.5: return 1; }
  switch (x) { case 1: case n + 1: return 1; case 2: break; }
  switch (x) { case 1.5: return 1; case zz: break; }
  switch (x) { case 1 ... 5: return 1; case n ... 7: break; }
  return 0;
}
