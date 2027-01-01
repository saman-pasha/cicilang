// the first declarator that is the unnamed class itself names it (1.6.214)
typedef struct { int a; int f(); } *TP, TV;
typedef struct { int a; int f(); } *TQ;
typedef struct { int a; int f(); } A5[2], S5;
typedef struct { int a; int f(); } const CT, T3;
typedef struct { int a; int f(); }
  *TX,
  TY;
int main() { return 0; }
