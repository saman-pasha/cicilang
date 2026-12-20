typedef unsigned long w2 __attribute__((aligned(sizeof(w2))));
struct s { w2 m[sizeof(w2)]; };
int main(void){return 0;}
