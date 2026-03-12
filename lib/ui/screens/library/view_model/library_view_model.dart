import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../../../data/repositories/songs/song_repository.dart';
import '../../../states/player_state.dart';
import '../../../../model/songs/song.dart';

enum AsyncValueState {loading, error, success}

class AsyncValue<T> {
  final T? data;
  final Object? error;
  final AsyncValueState state;

  AsyncValue._({this.data,this.error,required this.state});

  factory AsyncValue.loading(){
  return AsyncValue._(state: AsyncValueState.loading);
}

factory AsyncValue.success(T data){
  return AsyncValue._(state: AsyncValueState.success,
  data: data
  );
}

factory AsyncValue.error(Object error){
  return AsyncValue._(state: AsyncValueState.error,
  error: error
  );
}
}




class LibraryViewModel extends ChangeNotifier {
  final SongRepository songRepository;
  final PlayerState playerState;
  
  //async value for represent the 3 states : loading,error,sucess
  AsyncValue<List<Song>> _songsState = AsyncValue.loading();

  LibraryViewModel({required this.songRepository, required this.playerState}) {
    playerState.addListener(notifyListeners);

    // init
    _init();
  }

  //expose async state to ui
  AsyncValue<List<Song>> get songsState => _songsState;

  @override
  void dispose() {
    playerState.removeListener(notifyListeners);
    super.dispose();
  }

  void _init() async {
    // 1 - Fetch songs
    await _fetchSongs();
  }
  Future<void> _fetchSongs() async{
    //set loading state
    _songsState = AsyncValue.loading();
    notifyListeners();

    try{
      final songs = await songRepository.fetchSongs();

      //set sucess state
      _songsState = AsyncValue.success(songs);
    }catch (e){
      //set error state
      _songsState = AsyncValue.error(e);
    }
    notifyListeners();
  }

  bool isSongPlaying(Song song) => playerState.currentSong == song;

  void start(Song song) => playerState.start(song);
  void stop(Song song) => playerState.stop();
}
