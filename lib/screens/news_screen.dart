import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/news_model.dart';
import '../services/api_service.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {

  // bp: future variable to store async api result
  late Future<NewsResponse> futureNews;

  @override
  void initState() {// runs once when screen oprn
    super.initState();

    // Call API once when screen loads
    futureNews = ApiService().fetchNews();
  }

  // bp: open url in browser
  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);  // convert string to url
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: AppBar(
        title: const Text("News App"),
        centerTitle: true,
      ),

      // bp:connect api to ui
      body: FutureBuilder<NewsResponse>(
        future: futureNews,  // api result

        builder: (context, snapshot) {

          // bp: loading state
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // error state
          if (snapshot.hasError) {
            return const Center(child: Text("Error loading news"));
          }

          //  Extract data safely
          final articles = snapshot.data?.articles ?? [];

          // bp:show list from API
          return ListView.builder(
            itemCount: articles.length,

            itemBuilder: (context, index) {

              //  Get single article
              final article = articles[index];

              return GestureDetector(

                // open article on click
                onTap: () {
                  if (article.url != null) {
                    _launchURL(article.url!);
                  }
                },


                child: Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 3,

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // show img if avail
                      article.urlToImage != null
                          ? ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                        child: Image.network(
                          article.urlToImage!,
                          height: 200,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      )
                          : Container(
                        height: 200,
                        width: double.infinity,
                        color: Colors.grey[300],
                        child: const Icon(Icons.image, size: 50),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            //   null safety
                            Text(
                              article.title ?? "No Title",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 6), //

                            // desc
                            Text(
                              article.description ?? "",
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.grey),
                            ),

                            const SizedBox(height: 8),


                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment.spaceBetween,
                              children: [


                                Text(
                                  article.source?.name ?? "",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),

                                //fprmate date
                                Text(
                                  article.publishedAt != null
                                      ? article.publishedAt!.substring(0, 10)
                                      : "",
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black45,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}