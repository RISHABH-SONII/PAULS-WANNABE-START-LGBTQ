import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'package:animate_do/animate_do.dart';
import 'package:nb_utils/nb_utils.dart';
import 'package:ubuntu/Screens/components/privatepubliclytotal.dart';
import 'package:ubuntu/models/user_model.dart';
import 'package:ubuntu/network/rest_apis.dart';
import 'package:ubuntu/Screens/Tab.dart';
import 'package:ubuntu/utils/colors.dart';
import 'package:ubuntu/utils/model_keys.dart';
import 'package:ubuntu/utils/utls.dart';

class MySecrets extends StatefulWidget {
  @override
  _MySecretsState createState() => _MySecretsState();
}

class _MySecretsState extends State<MySecrets> {
  List<User> _leaderboardData = [];
  bool isloading = true;

  @override
  void initState() {
    super.initState();
    _fetchLeaderboardData();
  }

  Future<void> _fetchLeaderboardData() async {
    await fetchSecring().then((response) async {
      Rks.logger.d(response.data);

      List<User> allusers = [];
      response.data.forEach((element) async {
        allusers.add(User.fromJson(element));
      });
      setState(() {
        _leaderboardData = allusers;
        isloading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Secrets"),
        centerTitle: true,
      ),
      body: isloading
          ? Center(
              child: CircularProgressIndicator(
              color: primaryColor,
            ))
          : _leaderboardData.isEmpty
              ? Center(
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(255, 255, 255, 255),
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 10,
                          offset: Offset(0, 5),
                        ),
                      ],
                    ),
                    width: 300,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          "asset/icons/ic_swipe_tab.png",
                          width: 80,
                          height: 80,
                          errorBuilder: (context, error, stackTrace) =>
                              Icon(Icons.error),
                        ),
                        SizedBox(height: 20),
                        Text(
                          'No Orders Yet!',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'You have had no views. Add and update pix regularly for better '
                              'monetization. No porn they are for DM\'s only',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                        ),
                        20.height,
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pushReplacement(
                              context,
                              CupertinoPageRoute(
                                builder: (context) => Tabbar(null, null),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            padding: EdgeInsets.symmetric(
                                horizontal: 30, vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            'Swipe',
                            style: TextStyle(
                              color: whiteColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : GridView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2, // 2 cards per row
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.5, // Adjust the aspect ratio as needed
                  ),
                  itemCount: _leaderboardData.length,
                  itemBuilder: (context, index) {
                    return TopPlayerCard(
                      player: _leaderboardData[index],
                      rank: index + 1,
                    );
                  },
                ),
    );
  }
}

class TopPlayerCard extends StatelessWidget {
  final User player;
  final int rank;

  const TopPlayerCard({required this.player, required this.rank});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.black,
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            CupertinoPageRoute(
              builder: (context) => GridGalleryPublicTotal(
                showOverlays: false,
                theuser: player,
              ),
            ),
          );
        },
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundImage: NetworkImage(
                imageUrl(player.imageUrl![0]) ?? '',
              ),
              radius: 25,
            ),
            8.width,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    "${player.lastName ?? 'Player'} ${player.firstName}",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
                8.height,
                Text(
                  "${countVideos(player.privates!)} Videos\n${countImages(player.privates!)} Images",
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class PlayerCard extends StatelessWidget {
  final dynamic player;
  final int rank;

  const PlayerCard({required this.player, required this.rank});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(imageUrl(player['image']) ?? ''),
          radius: 20,
        ),
        title: Text(
          player['fullName'] ?? 'Player',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        subtitle: Text("Score: ${player['score'] ?? 0}"),
        trailing: Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.blueAccent.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            "#$rank",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.blueAccent,
            ),
          ),
        ),
      ),
    );
  }
}
