// 1.6.214: what [basic.start.main]/2 and /3 ask of the program's entry, each declaration an error of its own
void main(int);
double main(double d);
int main(char a, char **argv);
int main(int argc, char argv[]);
int main(int argc, char **argv, int *envp);
int main(int argc, char **argv, char **envp, int more);
int main(int argc, char *const *argv, const char *const *envp);
static int main(int argc, char *argv[]);
inline int main(int, const char **);
extern "C" {
int main(const int argc, char *argv[5], char **);
}
namespace n { double main(double); }
struct S { double main(double); };
template <class T>
int main();
typedef int I; typedef void F(int, unsigned char **);
F main;
[[noreturn]] I main(I, char **);
int main(...);
int use() { return zz; }
