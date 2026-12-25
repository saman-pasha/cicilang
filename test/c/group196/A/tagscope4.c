struct t { char a[sizeof(struct s { int q; })]; };
struct s { int b; };
enum { Z = sizeof(struct r { char x[7]; }) };
struct r { int b; };
struct a { struct { union k { int q; } y; } x; };
union k { int b; };
int main(void) { return 0; }
