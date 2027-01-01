struct S { int v; };
typedef struct S *lt1; typedef lt1 lt; namespace q { using lt1 = ::lt; inline int f(lt1 x) { return x->v; } }
int main() { S s{3}; return q::f(&s) - 3; }
