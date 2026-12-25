// the shapes of which the walk said no word, or not every word, until 1.6.196 (1.6.169): a name that GCC does not know after a definition's
// parameters; a vector's count that is a string (its error said since 1.6.191, two of the three lines); a list after a body that declares an object; a
// bit-field whose width is no literal; a definition's list after a list on an earlier line
int n2(int a) __attribute__((NSObject)) { return a; }
__attribute__((vector_size("s"))) long n6;
struct N8 { int m; } __attribute__((cold)) n8;
long n9 __attribute__((vector_size("s"))), n10;
enum { NW = 3 }; struct N12 { int b : NW __attribute__((cold)); };
__attribute__((common))
int n11(int a) __attribute__((cold)) { return a; }   // the list before the declaration on another line: its word alone, GCC's is left
int main(void) { return 0; }
