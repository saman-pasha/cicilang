// a bank of accounts: exceptions with a hierarchy, RAII transactions, static members, friend functions, const-correctness
extern "C" int printf(const char *, ...); extern "C" int snprintf(char *, unsigned long, const char *, ...);
class BankError { protected: char msg_[64]; public: BankError(const char *m) { snprintf(msg_, sizeof msg_, "%s", m); } virtual ~BankError() = default; virtual const char *what() const noexcept { return msg_; } virtual int code() const noexcept { return 1; } };
class Insufficient : public BankError { long need_; public: Insufficient(long need) : BankError(""), need_(need) { snprintf(msg_, sizeof msg_, "short of %ld", need); } int code() const noexcept override { return 2; } long need() const { return need_; } };
class Locked final : public BankError { public: using BankError::BankError; int code() const noexcept final { return 3; } };
class Account { static int count_; int id_; long bal_ = 0; bool locked_ = false; friend class Txn; friend bool operator==(const Account &a, const Account &b) { return a.id_ == b.id_; }
public: explicit Account(long b = 0) : id_(++count_), bal_(b) {} Account(const Account &) = delete; Account &operator=(const Account &) = delete; ~Account() { --count_; } int id() const { return id_; } long balance() const { return bal_; } void lock(bool l = true) { locked_ = l; }
  Account &operator+=(long v) { if (locked_) throw Locked("locked"); if (bal_ + v < 0) throw Insufficient(-(bal_ + v)); bal_ += v; return *this; } Account &operator-=(long v) { return *this += -v; } static int count() { return count_; } };
int Account::count_ = 0;
class Txn { Account &a_, &b_; long sa_, sb_; bool done_ = false; public: Txn(Account &a, Account &b) : a_(a), b_(b), sa_(a.bal_), sb_(b.bal_) {} ~Txn() { if (!done_) { a_.bal_ = sa_; b_.bal_ = sb_; printf("rollback\n"); } } void commit() { done_ = true; } };
void transfer(Account &from, Account &to, long v) { if (from == to) throw "same"; Txn t(from, to); to += v; from -= v; t.commit(); }
int attempt(Account &a, Account &b, long v) try { transfer(a, b, v); return 0; } catch (const Insufficient &e) { printf("%s (%ld)\n", e.what(), e.need()); return e.code(); } catch (const BankError &e) { printf("%s\n", e.what()); return e.code(); } catch (const char *m) { printf("%s\n", m); return 9; }
int main() { Account a(100), b; printf("%d", attempt(a, b, 30)); printf("%d", attempt(a, b, 300)); b.lock(); printf("%d", attempt(a, b, 1)); b.lock(false); printf("%d\n", attempt(a, a, 1)); { Account c{5}; printf("%d %d\n", c.id(), Account::count()); } printf("%ld %ld %d\n", a.balance(), b.balance(), Account::count());
  try { try { throw Insufficient(7); } catch (BankError &e) { printf("%d ", e.code()); throw; } } catch (Insufficient &e) { printf("%ld\n", e.need()); } }
