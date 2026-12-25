// a list of the program's over strings, a function over each, a file's handle in a class (1.6.214)
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <string>
#include <functional>
template <class T> class List { struct Node { T v; own Node *next; Node(T x, own Node *n) : v(std::move(x)), next(move(n)) {} }; own Node *head; size_t n;
public: List() : head(nullptr), n(0) {} List(const List &) = delete; List &operator=(const List &) = delete; ~List() { clear(); } void clear() { while (head) { own Node *t = move(head); head = move(t->next); delete t; } n = 0; }
  void push(T v) { head = new Node(std::move(v), move(head)); n++; } bool pop(T &out) { if (!head) return false; own Node *t = move(head); out = std::move(t->v); head = move(t->next); delete t; n--; return true; }
  void each(const std::function<void(const T &)> &f) const { for (const Node *p = head; p; p = p->next) f(p->v); } void reverse() { own Node *r = nullptr; while (head) { own Node *t = move(head); head = move(t->next); t->next = move(r); r = move(t); } head = move(r); } size_t size() const { return n; } };
class File { own FILE *f; public: explicit File(const char *p, const char *m) : f(std::fopen(p, m)) {} ~File() { if (f) std::fclose(f); } File(const File &) = delete; explicit operator bool() const { return f != nullptr; } bool line(std::string &s) { char b[64]; if (!std::fgets(b, sizeof b, f)) return false; s = b; if (!s.empty() && s.back() == '\n') s.pop_back(); return true; } };
int main() { List<std::string> l; l.push("a"); l.push("bb"); l.push("ccc"); l.reverse(); l.each([](const std::string &s) { std::printf("%s ", s.c_str()); }); std::string o; while (l.pop(o)) std::printf("%zu ", o.size()); std::printf("%zu\n", l.size()); File f("/nonexistent/x", "r"); std::printf("%d\n", (bool)f); return 0; }
