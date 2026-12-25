// a plain record that owns, made by a new-expression with braces, and an own member deleted by its name
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <new>
struct msg { own char *body; int prio; own msg *next; };
struct one { own msg *m = new msg{strdup("m"), 1, nullptr}; void set(const char *s) noexcept { if (m) free(m->body); delete m; m = new (std::nothrow) msg{strdup(s), 2, nullptr}; } ~one() { if (m) free(m->body); delete m; } };
class queue {
  own msg *head = nullptr; int n = 0;
public:
  ~queue() { while (head) pop(); }
  void push(const char *b, int p) noexcept { own msg *m = new (std::nothrow) msg{strdup(b), p, nullptr}; if (!m) return; m->next = move(head); head = move(m); n++; }
  void pop() noexcept { if (!head) return; own msg *m = move(head); head = move(m->next); free(m->body); delete m; n--; }
  const msg *front() const noexcept tie this { return head; }
  int size() const noexcept { return n; }
};
int main() {
  own msg *a = new msg{strdup("a"), 1, nullptr}; puts(a->body); free(a->body); delete a;
  own msg *b = new msg{nullptr, 2}; delete b; own msg *c = new msg{}; c->body = strdup("z"); puts(c->body); free(c->body); delete c;
  one o; o.set("set"); puts(o.m ? o.m->body : "-");
  queue q; q.push("x", 1); q.push("yy", 2); q.push("zzz", 3); while (const msg *m = q.front()) { printf("%s/%d ", m->body, m->prio); q.pop(); if (q.size() == 1) break; } q.push("d", 4); printf("%d\n", q.size());
  return 0;
}
