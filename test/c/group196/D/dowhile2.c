/* what follows a do with no while is skipped to its `;', and the read goes on after it (1.6.214) */
int f(int x) {
  do { x = undecl1; }
  x--;
  return undecl2; }
int g(int x) {
  do x = undecl3;
  x--;
  return undecl4; }
int h(int x) {
  for (;;) {
    do { if (x) { x = undecl5; } }
    whle (x);
    break; }
  return undecl6; }
