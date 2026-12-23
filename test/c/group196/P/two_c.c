/* a const object's value is its own file's: the next file of the command has none for the name (two_d.c) */
const int K = 5;
const double D = 2.5;
int table_c[K];
int f(int n) { switch (n) { case K: return 1; } return 0; }
