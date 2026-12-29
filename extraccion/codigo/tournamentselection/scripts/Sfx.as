package
{
   import buttons.SoundButton;
   import com.reintroducing.sound.SoundManager;
   import flash.media.Sound;
   import flash.media.SoundMixer;
   import flash.media.SoundTransform;
   import flash.utils.Dictionary;
   
   public class Sfx
   {
      
      private static var _sfxIds:Vector.<String> = new Vector.<String>();
      
      private static var _musicIds:Vector.<String> = new Vector.<String>();
      
      private static var _currentMusicPlaying:String = "";
      
      private static var _volumes:Dictionary = new Dictionary(true);
      
      private static var _masterVolume:Number = 1;
      
      private static var _muted:Boolean = false;
      
      private static var _soundManager:SoundManager = null;
      
      private static var _soundButtons:Vector.<SoundButton> = new Vector.<SoundButton>();
      
      public function Sfx()
      {
         super();
      }
      
      public static function get Muted() : Boolean
      {
         return _muted;
      }
      
      public static function get Volumes() : Dictionary
      {
         return _volumes;
      }
      
      public static function Init() : void
      {
         _soundManager = SoundManager.getInstance();
         Volume = Config.master_volume;
      }
      
      public static function AddSoundButton(param1:SoundButton) : void
      {
         param1.onButtonClick = ToggleMute;
         param1.SoundMuted(_muted);
         _soundButtons.push(param1);
      }
      
      private static function UpdateAllSoundButtons() : void
      {
         var _loc1_:SoundButton = null;
         for each(_loc1_ in _soundButtons)
         {
            _loc1_.SoundMuted(_muted);
         }
      }
      
      public static function AddSound(param1:String, param2:Sound, param3:Boolean = false) : void
      {
         if(SoundExists(param1))
         {
            Debugger.Log("WARNING! TRYING TO ADD ALREADY ADDED SOUND (" + param1 + "). Skipping...");
            return;
         }
         _soundManager.AddSound(param1,param2);
         _volumes[param1] = GetVolumeFromConfig(param1);
         if(param3)
         {
            _musicIds.push(param1);
         }
         else
         {
            _sfxIds.push(param1);
         }
      }
      
      public static function SoundExists(param1:String) : Boolean
      {
         return _sfxIds.indexOf(param1) >= 0 || _musicIds.indexOf(param1) >= 0;
      }
      
      public static function PlaySoundLoop(param1:String, param2:Boolean = true, param3:Number = -1, param4:Number = 0, param5:Number = 0) : void
      {
         if(param2 || !IsPlaying(param1))
         {
            if(param3 == -1)
            {
               param3 = Number(_volumes[param1]);
            }
            _soundManager.playSound(param1,param3 * Volume,param5,int.MAX_VALUE,param4);
         }
      }
      
      public static function PlaySound(param1:String, param2:Boolean = true, param3:Number = -1, param4:Number = 0, param5:int = 0, param6:Number = 0) : void
      {
         if(!SoundExists(param1))
         {
            AddSound(param1,ExternalLoader.Instance.GetNewInstance(param1,"sounds.swf") as Sound,false);
         }
         if(param2 || !IsPlaying(param1))
         {
            if(param3 == -1)
            {
               param3 = Number(_volumes[param1]);
            }
            _soundManager.playSound(param1,param3 * Volume,param6,param5,param4);
         }
      }
      
      public static function IsPlaying(param1:String) : Boolean
      {
         return _soundManager.IsPlaying(param1);
      }
      
      public static function PauseSound(param1:String, param2:int = 999999) : *
      {
         _soundManager.pauseSound(param1,null,param2);
      }
      
      public static function StopSound(param1:String, param2:int = 999999) : *
      {
         if(param1 != null)
         {
            _soundManager.stopSound(param1,null,param2);
         }
         if(param1 == _currentMusicPlaying)
         {
            _currentMusicPlaying = null;
         }
      }
      
      public static function SetGainOverCurrent(param1:String, param2:Number) : void
      {
         _soundManager.setSoundVolume(param1,param2 * Volume);
      }
      
      public static function get Volume() : Number
      {
         return _masterVolume;
      }
      
      public static function set Volume(param1:Number) : void
      {
         _masterVolume = param1;
      }
      
      public static function get currentMusicPlaying() : String
      {
         return _currentMusicPlaying;
      }
      
      public static function GetVolumeFromConfig(param1:String) : Number
      {
         var _loc2_:Number = Config.getValue("Volume_" + param1);
         if(isNaN(_loc2_))
         {
            _loc2_ = 1;
         }
         return _loc2_;
      }
      
      public static function ToggleMute(param1:Boolean) : void
      {
         Debugger.Log("SFX - TOGGLE MUTE (" + param1 + ")");
         Debugger.LogStack();
         var _loc2_:SoundTransform = SoundMixer.soundTransform;
         _muted = param1;
         _loc2_.volume = _muted ? 0 : Config.master_volume;
         UpdateAllSoundButtons();
         SoundMixer.soundTransform = _loc2_;
      }
      
      public static function Pause() : void
      {
         _soundManager.pauseAllSounds();
      }
      
      public static function Resume() : void
      {
         _soundManager.resumeAllPausedSounds();
      }
      
      public static function PlayMusic(param1:String, param2:Number = 0, param3:Number = 0) : void
      {
         var mId:String;
         var sndAParar:String = null;
         var musicId:String = param1;
         var fadeSeconds:Number = param2;
         var startTime:Number = param3;
         Debugger.Log("<--SFX-->  musicId: " + musicId + " - while playing " + _currentMusicPlaying);
         if(musicId == _currentMusicPlaying)
         {
            return;
         }
         mId = "";
         if(fadeSeconds > 0)
         {
            PlaySoundLoop(musicId,true,0,0,startTime);
            Sfx.FadeSound(musicId,GetVolumeFromConfig(musicId) * Volume,fadeSeconds);
            for each(mId in _musicIds)
            {
               if(mId != musicId && IsPlaying(mId))
               {
                  sndAParar = mId;
                  Sfx.FadeSound(mId,0,fadeSeconds,-1,function():*
                  {
                     Sfx.StopSound(sndAParar);
                  });
               }
            }
         }
         else
         {
            PlaySoundLoop(musicId,true,-1,0,startTime);
            for each(mId in _musicIds)
            {
               if(mId != musicId && IsPlaying(mId))
               {
                  StopSound(mId);
               }
            }
         }
         _currentMusicPlaying = musicId;
      }
      
      public static function FadeSound(param1:String, param2:Number = 0, param3:Number = 1, param4:Number = -1, param5:Function = null) : void
      {
         if(param1 != null)
         {
            if(!param4 || param4 != -1)
            {
               _soundManager.setSoundVolume(param1,Volume * param4);
            }
            _soundManager.fadeSound(param1,param2,param3,param5);
            if(param1 == _currentMusicPlaying)
            {
               _currentMusicPlaying = null;
            }
         }
      }
      
      public static function StopAllSounds() : void
      {
         var _loc1_:String = null;
         var _loc2_:String = null;
         for each(_loc1_ in _sfxIds)
         {
            StopSound(_loc1_);
         }
         for each(_loc2_ in _musicIds)
         {
            StopSound(_loc2_);
         }
      }
      
      public static function Destroy() : void
      {
         StopAllSounds();
         _soundManager.stopAllSounds();
         _soundManager.removeAllSounds();
      }
      
      public static function NextMusic() : void
      {
         var _loc3_:String = null;
         var _loc1_:String = null;
         var _loc2_:String = null;
         for each(_loc3_ in _musicIds)
         {
            if(_loc1_ == null)
            {
               _loc1_ = _loc3_;
            }
            if(IsPlaying(_loc3_))
            {
               _loc2_ = _loc3_;
            }
            else if(_loc2_ != null)
            {
               _loc1_ = _loc3_;
            }
         }
         PlayMusic(_loc1_);
      }
      
      public static function PrevMusic() : void
      {
         var _loc5_:String = null;
         var _loc6_:int = 0;
         var _loc1_:Array = new Array();
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:String = null;
         for each(_loc5_ in _musicIds)
         {
            _loc1_.push(_loc5_);
            if(IsPlaying(_loc5_))
            {
               _loc3_ = _loc2_;
            }
            _loc2_++;
         }
         _loc6_ = _loc3_ > 0 ? int(_loc3_ - 1) : int(_loc1_.length - 1);
         _loc4_ = _loc1_[_loc6_] as String;
         PlayMusic(_loc4_);
      }
      
      public static function GetSoundPosition(param1:String) : Number
      {
         return _soundManager.getSoundPosition(param1);
      }
      
      public static function GetSoundDuration(param1:String) : Number
      {
         return _soundManager.getSoundDuration(param1);
      }
   }
}

