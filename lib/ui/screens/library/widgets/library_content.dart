import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../model/songs/song.dart';
import '../../../theme/theme.dart';
import '../../../widgets/song/song_tile.dart';
import '../view_model/library_view_model.dart';

class LibraryContent extends StatelessWidget {
  const LibraryContent({super.key});

  @override
  Widget build(BuildContext context) {
    LibraryViewModel mv = context.watch<LibraryViewModel>();

    AsyncValue<List<Song>> asyncValue = mv.songsState;

    Widget content;

    switch (asyncValue.state) {
      case AsyncValueState.loading:
        content = const Center(
          child: CircularProgressIndicator(),
        );
        break;

      case AsyncValueState.error:
        content = const Center(
          child: Text('Something went wrong'),
        );
        break;

      case AsyncValueState.success:
        List<Song> songs = asyncValue.data!;

        content = ListView.builder(
          itemCount: songs.length,
          itemBuilder: (context, index) => SongTile(
            song: songs[index],
            isPlaying: mv.isSongPlaying(songs[index]),
            onTap: () {
              mv.start(songs[index]);
            },
          ),
        );
        break;
    }

    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        children: [
          const SizedBox(height: 16),
          Text("Library", style: AppTextStyles.heading),
          const SizedBox(height: 50),

          Expanded(
            child: content,
          ),
        ],
      ),
    );
  }
}