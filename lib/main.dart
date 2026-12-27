import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MDApp());
}

final auth = FirebaseAuth.instance;
final db = FirebaseFirestore.instance;

class MDApp extends StatelessWidget {
  const MDApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MD MESSENGER',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.indigo,
        ),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: auth.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          if (snapshot.hasData) {
            return const HomePage();
          }

          return const LoginPage();
        },
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final username = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  bool register = false;
  bool loading = false;
  bool hidePassword = true;
  String error = '';

  @override
  void dispose() {
    username.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    final userName = username.text.trim();
    final userEmail = email.text.trim();
    final pass = password.text;

    if (userEmail.isEmpty || pass.isEmpty) {
      setState(() => error = 'Enter email and password.');
      return;
    }

    if (register &&
        (userName.length < 3 || pass.length < 6)) {
      setState(() {
        error =
            'Username must have at least 3 characters and password at least 6.';
      });
      return;
    }

    setState(() {
      loading = true;
      error = '';
    });

    try {
      if (register) {
        final result =
            await auth.createUserWithEmailAndPassword(
          email: userEmail,
          password: pass,
        );

        final user = result.user!;

        await user.updateDisplayName(userName);

        await db.collection('users').doc(user.uid).set({
          'uid': user.uid,
          'username': userName,
          'nameKey': userName.toLowerCase(),
          'createdAt': FieldValue.serverTimestamp(),
        });
      } else {
        await auth.signInWithEmailAndPassword(
          email: userEmail,
          password: pass,
        );
      }
    } on FirebaseAuthException catch (e) {
      String message;

      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email already has an account.';
          break;
        case 'invalid-email':
          message = 'Enter a valid email address.';
          break;
        case 'weak-password':
          message = 'Choose a stronger password.';
          break;
        case 'invalid-credential':
        case 'wrong-password':
        case 'user-not-found':
          message = 'Incorrect email or password.';
          break;
        case 'network-request-failed':
          message = 'Check your internet connection.';
          break;
        default:
          message = e.message ?? 'Authentication failed.';
      }

      if (mounted) {
        setState(() => error = message);
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          error =
              'Something went wrong. Please try again.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.blue,
                      Colors.purple,
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.forum_rounded,
                  color: Colors.white,
                  size: 65,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'MD MESSENGER',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.indigo,
                ),
              ),
              const Text('BIN YAHYA TECH'),
              const SizedBox(height: 35),
              Text(
                register
                    ? 'Create Account'
                    : 'Welcome Back',
                style: const TextStyle(fontSize: 22),
              ),
              const SizedBox(height: 20),

              if (register) ...[
                TextField(
                  controller: username,
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
              ],

              TextField(
                controller: email,
                keyboardType:
                    TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 15),

              TextField(
                controller: password,
                obscureText: hidePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon:
                      const Icon(Icons.lock),
                  border:
                      const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        hidePassword =
                            !hidePassword;
                      });
                    },
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
              ),

              if (error.isNotEmpty) ...[
                const SizedBox(height: 15),
                Text(
                  error,
                  style: const TextStyle(
                    color: Colors.red,
                  ),
                ),
              ],

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: loading ? null : submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.all(15),
                  ),
                  child: loading
                      ? const CircularProgressIndicator()
                      : Text(
                          register
                              ? 'REGISTER'
                              : 'LOGIN',
                        ),
                ),
              ),

              TextButton(
                onPressed: loading
                    ? null
                    : () {
                        setState(() {
                          register = !register;
                          error = '';
                        });
                      },
                child: Text(
                  register
                      ? 'Already have an account? Login'
                      : 'New user? Create account',
                ),
              ),

              const SizedBox(height: 25),
              const Text(
                'Connect • Chat • Stay Together',
                style: TextStyle(color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String makeChatId(String a, String b) {
  final ids = [a, b]..sort();
  return '${ids[0]}_${ids[1]}';
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final search = TextEditingController();

  String searchText = '';
  bool searching = false;

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void showError(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> openUser(
    String otherId,
    String otherName,
  ) async {
    final me = auth.currentUser;

    if (me == null || me.uid == otherId) {
      return;
    }

    final chatId = makeChatId(
      me.uid,
      otherId,
    );

    final chat =
        db.collection('chats').doc(chatId);

    try {
      final existing = await chat.get();

      if (!existing.exists) {
        await chat.set({
          'members': [me.uid, otherId],
          'createdAt':
              FieldValue.serverTimestamp(),
        });
      }

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChatPage(
            chatId: chatId,
            contact: otherName,
          ),
        ),
      );
    } catch (_) {
      showError(
        'Could not open chat. Check your connection or database rules.',
      );
    }
  }

  Widget avatar(String name) {
    return CircleAvatar(
      backgroundColor: Colors.indigo,
      child: Text(
        name.isEmpty
            ? '?'
            : name[0].toUpperCase(),
        style:
            const TextStyle(color: Colors.white),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = auth.currentUser!;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        title: const Text('MD MESSENGER'),
        actions: [
          IconButton(
            onPressed: () async {
              await auth.signOut();
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),

      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            color: Colors.indigo.shade50,
            child: Text(
              'Welcome, ${me.displayName ?? me.email ?? 'User'}!',
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: search,
              onChanged: (value) {
                setState(() {
                  searchText =
                      value.trim().toLowerCase();
                  searching =
                      searchText.isNotEmpty;
                });
              },
              decoration: InputDecoration(
                hintText: 'Search username...',
                prefixIcon:
                    const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    search.clear();
                    setState(() {
                      searchText = '';
                      searching = false;
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(25),
                ),
              ),
            ),
          ),

          Expanded(
            child: searching
                ? searchUsers(me.uid)
                : chatList(me.uid),
          ),
        ],
      ),
    );
  }

  Widget searchUsers(String myId) {
    return StreamBuilder<QuerySnapshot>(
      stream: db
          .collection('users')
          .orderBy('nameKey')
          .startAt([searchText])
          .endAt(['$searchText\uf8ff'])
          .limit(20)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Search unavailable. Check Firestore rules.',
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final users = snapshot.data!.docs
            .where((doc) => doc.id != myId)
            .toList();

        if (users.isEmpty) {
          return const Center(
            child: Text('No registered users found.'),
          );
        }

        return ListView.builder(
          itemCount: users.length,
          itemBuilder: (context, index) {
            final doc = users[index];

            final data =
                doc.data() as Map<String, dynamic>;

            final name =
                data['username'] ?? 'User';

            return ListTile(
              leading: avatar(name),
              title: Text(name),
              subtitle:
                  const Text('Registered user'),
              trailing:
                  const Icon(Icons.person_add),
              onTap: () {
                openUser(doc.id, name);
              },
            );
          },
        );
      },
    );
  }

  Widget chatList(String myId) {
    return StreamBuilder<QuerySnapshot>(
      stream: db
          .collection('chats')
          .where(
            'members',
            arrayContains: myId,
          )
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Chats unavailable. Check Firestore rules.',
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final chats = snapshot.data!.docs;

        if (chats.isEmpty) {
          return const Center(
            child: Text(
              'No chats yet.\nSearch for a friend to start.',
              textAlign: TextAlign.center,
            ),
          );
        }

        return ListView.builder(
          itemCount: chats.length,
          itemBuilder: (context, index) {
            final chat = chats[index];

            final data =
                chat.data() as Map<String, dynamic>;

            final members =
                List<String>.from(
              data['members'],
            );

            final otherId = members.firstWhere(
              (id) => id != myId,
            );

            return FutureBuilder<
                DocumentSnapshot>(
              future: db
                  .collection('users')
                  .doc(otherId)
                  .get(),
              builder: (context, userSnapshot) {
                String name = 'User';

                if (userSnapshot.hasData &&
                    userSnapshot.data!.exists) {
                  final userData =
                      userSnapshot.data!.data()
                          as Map<String, dynamic>;

                  name =
                      userData['username'] ??
                          'User';
                }

                return ListTile(
                  leading: avatar(name),
                  title: Text(name),
                  subtitle: const Text(
                    'Tap to open conversation',
                  ),
                  trailing: const Icon(
                    Icons.chevron_right,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChatPage(
                          chatId: chat.id,
                          contact: name,
                        ),
                      ),
                    );
                  },
                );
              },
            );
          },
        );
      },
    );
  }
}

class ChatPage extends StatefulWidget {
  final String chatId;
  final String contact;

  const ChatPage({
    super.key,
    required this.chatId,
    required this.contact,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final message = TextEditingController();
  bool sending = false;

  @override
  void dispose() {
    message.dispose();
    super.dispose();
  }

  Future<void> sendMessage() async {
    final text = message.text.trim();
    final me = auth.currentUser;

    if (text.isEmpty ||
        me == null ||
        sending) {
      return;
    }

    setState(() => sending = true);

    try {
      await db
          .collection('chats')
          .doc(widget.chatId)
          .collection('messages')
          .add({
        'text': text,
        'senderId': me.uid,
        'createdAt':
            FieldValue.serverTimestamp(),
      });

      if (mounted &&
          message.text.trim() == text) {
        message.clear();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          const SnackBar(
            content: Text(
              'Message not sent. Please try again.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final myId = auth.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        title: Text(widget.contact),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: db
                  .collection('chats')
                  .doc(widget.chatId)
                  .collection('messages')
                  .orderBy('createdAt')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(
                    child: Text(
                      'Messages unavailable.',
                    ),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child:
                        CircularProgressIndicator(),
                  );
                }

                final messages =
                    snapshot.data!.docs;

                if (messages.isEmpty) {
                  return const Center(
                    child: Text(
                      'Start your conversation!',
                    ),
                  );
                }

                return ListView.builder(
                  padding:
                      const EdgeInsets.all(12),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final data =
                        messages[index].data()
                            as Map<String, dynamic>;

                    final mine =
                        data['senderId'] == myId;

                    return Align(
                      alignment: mine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        margin:
                            const EdgeInsets.all(5),
                        padding:
                            const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: mine
                              ? Colors.indigo
                              : Colors.grey.shade200,
                          borderRadius:
                              BorderRadius.circular(
                            15,
                          ),
                        ),
                        child: Text(
                          data['text'] ?? '',
                          style: TextStyle(
                            color: mine
                                ? Colors.white
                                : Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: message,
                      decoration: InputDecoration(
                        hintText:
                            'Type a message...',
                        border: OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            25,
                          ),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed:
                        sending ? null : sendMessage,
                    icon: const Icon(
                      Icons.send,
                      color: Colors.indigo,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
