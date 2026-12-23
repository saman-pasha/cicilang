class { int a; };
union { int b; };
struct {};
struct { int c; };
union {};
class {};
static union { int u1; };
namespace n { struct { int d; }; union { int z; }; static union { int zz; }; }
extern "C" { struct { int e; }; }
int main() { return 0; }
