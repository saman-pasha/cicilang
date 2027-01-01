// a qualifier after a record is of its declaration (1.6.196)
struct G1 { int g; } const;
struct G2 { struct G3 { int g; } const g3; int k; };
int main() { return 0; }
