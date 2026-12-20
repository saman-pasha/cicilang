typedef unsigned long word;
typedef unsigned long word __attribute__ ((aligned (sizeof(word))));
union u { word w[sizeof(word)]; };
struct s { int type; union { double f; word w[(sizeof(double)+sizeof(word)-1)/sizeof(word)]; } value; };
int main(void) { return 0; }
