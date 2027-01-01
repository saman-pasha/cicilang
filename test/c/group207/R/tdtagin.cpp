// ... AND IN A CLASS IT IS A CLASH (1.6.207; [class.mem.general]/5)
struct Out { typedef struct In In; struct In { int k; }; int v; };
int main() { return 0; }
