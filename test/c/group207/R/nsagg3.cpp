// CASTS TO A NAMESPACE'S PLAIN STRUCT BY ITS PATH AND BY A TYPEDEF (1.6.219)
namespace n { struct M { int a; }; }
struct S { int k; };
typedef n::M MM;
int main() { S s; (void)(MM)s; (void)static_cast<MM>(s); (void)(n::M)s; return 0; }
