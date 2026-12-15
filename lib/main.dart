
import 'package:flutter/material.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    ),
  );
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  bool isChatOpen = false;

  final TextEditingController controller =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  List<Map<String, String>> messages = [];

  // SEND MESSAGE
  void sendMessage() async {
    String text = controller.text.trim();

    if (text.isEmpty) return;

    setState(() {
      messages.add({
        "sender": "user",
        "message": text,
        "time": TimeOfDay.now().format(context),
      });

      controller.clear();
    });

    scrollToBottom();

    // DEMO BOT REPLY
    await Future.delayed(
      const Duration(seconds: 1),
    );

    if (!mounted) return;

    setState(() {
      messages.add({
        "sender": "bot",
        "message": "Hi! What would you like to order?",
        "time": TimeOfDay.now().format(context),
      });
    });

    scrollToBottom();
  }

  // SCROLL TO LATEST MESSAGE
  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    controller.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: Stack(
        children: [

          // MAIN APPLICATION
          Positioned.fill(
            child: SafeArea(
              child: Column(
                children: [

                  // MAIN MENU
                  Row(
                    children: [
                      PopupMenuButton<String>(
                        icon: const Icon(Icons.menu),
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: "Home",
                            child: Text("Home"),
                          ),
                          const PopupMenuItem(
                            value: "Settings",
                            child: Text("Settings"),
                          ),
                        ],
                      ),

                      const Text(
                        "Burger Menu",
                        style: TextStyle(fontSize: 20),
                      ),
                    ],
                  ),

                  const Expanded(
                    child: Center(
                      child: Text("Hello there, Welcome !!"),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // FLOATING CHAT WINDOW
          if (isChatOpen)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16),

                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 820,
                    maxHeight: 500,
                  
                  ),

                  child: SizedBox(
                    width: screenWidth * 0.82,
                    height: screenHeight * 0.58,

                    child: Material(
                      elevation: 15,
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(25),
                      clipBehavior: Clip.antiAlias,

                      child: Column(
                        children: [

                          // BLUE HEADER
                          Container(
                            height: 60,
                            width: double.infinity,
                            color: const Color.fromARGB(255, 2, 26, 49),

                            alignment: Alignment.centerRight,

                            child: IconButton(
                              onPressed: () {
                                setState(() {
                                  isChatOpen = false;
                                });
                              },

                              icon: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 28,
                              ),
   
                            ),
                          ),

                          // CHAT CONVERSATION
                          Expanded(
                            child: Container(
                              width: double.infinity,
                              color: const Color(0xFFF7F8FC),

                              child: ListView.builder(
                                controller: scrollController,
                                padding: const EdgeInsets.all(18),

                                itemCount: messages.length,

                                itemBuilder: (context, index) {

                                  bool isUser =
                                      messages[index]["sender"] == "user";

                                  return Padding(
                                    padding: const EdgeInsets.only(
                                      bottom: 16,
                                    ),

                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      mainAxisAlignment: isUser
                                          ? MainAxisAlignment.end
                                          : MainAxisAlignment.start,

                                      children: [

                                        // BOT AVATAR
                                        if (!isUser) ...[
                                          const CircleAvatar(
                                            radius: 25,
                                            backgroundColor:
                                                Color(0xFFD9EAFE),

                                            child: Icon(
                                              Icons.smart_toy,
                                              color: Color(0xFF0878E8),
                                              size: 30,
                                            ),
                                          ),

                                          const SizedBox(width: 12),
                                        ],

                                        // MESSAGE AND TIME
                                        Flexible(
                                          child: Column(
                                            crossAxisAlignment: isUser
                                                ? CrossAxisAlignment.end
                                                : CrossAxisAlignment.start,

                                            children: [

                                              // MESSAGE BUBBLE
                                              Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 20,
                                                  vertical: 16,
                                                ),

                                                decoration: BoxDecoration(
                                                  color: isUser
                                                      ? const Color(0xFF0878E8)
                                                      : const Color(0xFFE1E6F2),

                                                  borderRadius:
                                                      BorderRadius.circular(22),
                                                ),

                                                child: Text(
                                                  messages[index]["message"]!,

                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    color: isUser
                                                        ? Colors.white
                                                        : Colors.black87,
                                                  ),
                                                ),
                                              ),

                                              const SizedBox(height: 6),

                                              // TIMESTAMP
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  horizontal: 8,
                                                ),

                                                child: Text(
                                                  messages[index]["time"]!,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.blueGrey,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),

                          // MESSAGE INPUT AREA
                          Container(
                            padding: const EdgeInsets.fromLTRB(
                              20, 12, 16, 18,
                            ),

                            color: Colors.white,

                            child: Row(
                              children: [

                                // TEXT FIELD
                                Expanded(
                                  child: TextField(
                                    controller: controller,

                                    onSubmitted: (_) => sendMessage(),

                                    decoration: InputDecoration(
                                      hintText: "Type a message...",

                                      filled: true,
                                      fillColor:
                                          const Color(0xFFF0F1F8),

                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 22,
                                        vertical: 16,
                                      ),

                                      border: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(30),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFB8BED0),
                                        ),
                                      ),

                                      enabledBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(30),
                                        borderSide: const BorderSide(
                                          color: Color(0xFFB8BED0),
                                        ),
                                      ),

                                      focusedBorder: OutlineInputBorder(
                                        borderRadius:
                                            BorderRadius.circular(30),
                                        borderSide: const BorderSide(
                                          color: Colors.blue,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                // SEND BUTTON
                                SizedBox(
                                  height: 58,
                                  width: 58,

                                  child: IconButton.filled(
                                    onPressed: sendMessage,

                                    style: IconButton.styleFrom(
                                      backgroundColor:
                                         const Color.fromARGB(255, 2, 26, 49),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(15),
                                      ),
                                    ),

                                    icon: const Icon(
                                      Icons.send,
                                      color: Colors.white,
                                      size: 27,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),

          // FLOATING CHAT ICON
          Positioned(
            right: 25,
            bottom: 25,

            child: FloatingActionButton(
              backgroundColor:const Color.fromARGB(255, 2, 26, 49),

              onPressed: () {
                setState(() {
                  isChatOpen = !isChatOpen;
                });
              },

              child: const Icon(
                Icons.chat_bubble,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
