namespace n { struct n { int a; }; int k; }
using namespace n;
namespace m { struct q { int b; }; }
using namespace m;
struct q2 { int c; };
int main() { m::q y; ::n::n z; n::k = 1; return 0; }
