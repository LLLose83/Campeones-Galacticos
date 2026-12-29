package com.reintroducing.sound
{
   import com.greensock.TweenLite;
   import com.greensock.plugins.SoundTransformPlugin;
   import com.greensock.plugins.TweenPlugin;
   import flash.events.Event;
   import flash.media.Sound;
   import flash.media.SoundChannel;
   import flash.media.SoundTransform;
   import flash.system.ApplicationDomain;
   import flash.utils.Dictionary;
   import flash.utils.getQualifiedClassName;
   
   public class SoundManager
   {
      
      private static var _instance:SoundManager;
      
      private static var _allowInstance:Boolean;
      
      private var _soundsDict:Dictionary;
      
      private var _mutedSounds:Array = null;
      
      private var _mutedVolumes:Array = null;
      
      private var _applicationDomain:ApplicationDomain = null;
      
      public function SoundManager()
      {
         super();
         this._soundsDict = new Dictionary(true);
         if(!SoundManager._allowInstance)
         {
            throw new Error("Error: Use SoundManager.getInstance() instead of the new keyword.");
         }
         TweenPlugin.activate([SoundTransformPlugin]);
      }
      
      public static function getInstance() : SoundManager
      {
         if(SoundManager._instance == null)
         {
            SoundManager._allowInstance = true;
            SoundManager._instance = new SoundManager();
            SoundManager._allowInstance = false;
         }
         return SoundManager._instance;
      }
      
      public function set MyApplicationDomain(param1:ApplicationDomain) : void
      {
         this._applicationDomain = param1;
      }
      
      public function AddSound(param1:String, param2:Sound) : void
      {
         this._soundsDict[param1] = new SoundObject(param1,param2);
      }
      
      public function removeSound(param1:String) : void
      {
         delete this._soundsDict[param1];
      }
      
      public function removeAllSounds() : void
      {
         this._soundsDict = new Dictionary(true);
      }
      
      public function playSound(param1:String, param2:Number = 1, param3:Number = 0, param4:int = 0, param5:Number = 0) : void
      {
         var _loc6_:SoundObject = this._soundsDict[param1];
         var _loc7_:SoundChannel = _loc6_.sound.play(param3,param4,new SoundTransform(param2,param5));
         _loc7_.addEventListener(Event.SOUND_COMPLETE,this.OnSoundComplete(param1));
         var _loc8_:SoundChannelInfo = new SoundChannelInfo();
         _loc8_.position = param3;
         _loc8_.playing = true;
         _loc8_.paused = false;
         _loc8_.volume = param2;
         _loc8_.startTime = param3;
         _loc8_.loops = param4;
         _loc8_.pausedByAll = false;
         _loc6_.channelsInfo[_loc7_] = _loc8_;
         ++_loc6_.numPlays;
         _loc6_.paused = false;
      }
      
      private function OnSoundComplete(param1:String) : Function
      {
         var $name:String = param1;
         return function(param1:Event):void
         {
            stopSound($name,param1.currentTarget as SoundChannel);
         };
      }
      
      public function stopSound(param1:String, param2:SoundChannel = null, param3:int = 999999) : void
      {
         var _loc4_:SoundObject = null;
         var _loc5_:Object = null;
         if(param2)
         {
            this.stopSndChannel(param1,param2);
         }
         else
         {
            _loc4_ = this._soundsDict[param1];
            for(_loc5_ in _loc4_.channelsInfo)
            {
               this.stopSndChannel(param1,_loc5_ as SoundChannel);
               if(--param3 == 0)
               {
                  return;
               }
            }
         }
      }
      
      private function stopSndChannel(param1:String, param2:SoundChannel) : void
      {
         var _loc3_:SoundObject = this._soundsDict[param1];
         var _loc4_:SoundChannelInfo = _loc3_.channelsInfo[param2];
         if(_loc3_ != null && _loc4_ != null)
         {
            param2.stop();
            param2.removeEventListener(Event.SOUND_COMPLETE,this.OnSoundComplete(param1));
            --_loc3_.numPlays;
            delete _loc3_.channelsInfo[param2];
         }
      }
      
      public function pauseSound(param1:String, param2:SoundChannel = null, param3:int = 999999) : void
      {
         var _loc4_:SoundObject = null;
         var _loc5_:Object = null;
         if(param2)
         {
            this.pauseSndChannel(param1,param2);
         }
         else
         {
            _loc4_ = this._soundsDict[param1];
            for(_loc5_ in _loc4_.channelsInfo)
            {
               this.pauseSndChannel(param1,_loc5_ as SoundChannel);
               if(--param3 == 0)
               {
                  return;
               }
            }
         }
      }
      
      private function pauseSndChannel(param1:String, param2:SoundChannel) : void
      {
         var _loc3_:SoundObject = this._soundsDict[param1];
         var _loc4_:SoundChannelInfo = _loc3_.channelsInfo[param2];
         if(_loc3_ != null && _loc4_ != null)
         {
            param2.stop();
            param2.removeEventListener(Event.SOUND_COMPLETE,this.OnSoundComplete(param1));
            --_loc3_.numPlays;
            delete _loc3_.channelsInfo[param2];
         }
      }
      
      public function playAllSounds(param1:Boolean = false) : void
      {
      }
      
      public function stopAllSounds(param1:Boolean = true) : void
      {
         var _loc2_:String = null;
         for(_loc2_ in this._soundsDict)
         {
            this.stopSound(_loc2_);
         }
      }
      
      public function pauseAllSounds() : void
      {
         var _loc1_:SoundObject = null;
         var _loc2_:Object = null;
         var _loc3_:SoundChannelInfo = null;
         var _loc4_:SoundChannel = null;
         for each(_loc1_ in this._soundsDict)
         {
            for(_loc2_ in _loc1_.channelsInfo)
            {
               _loc3_ = _loc1_.channelsInfo[_loc2_];
               _loc4_ = _loc2_ as SoundChannel;
               _loc4_.stop();
               _loc3_.paused = true;
            }
         }
      }
      
      public function resumeAllPausedSounds() : void
      {
         var _loc1_:SoundObject = null;
         var _loc2_:Object = null;
         var _loc3_:SoundChannel = null;
         var _loc4_:SoundChannelInfo = null;
         for each(_loc1_ in this._soundsDict)
         {
            for(_loc2_ in _loc1_.channelsInfo)
            {
               _loc3_ = _loc2_ as SoundChannel;
               _loc4_ = _loc1_.channelsInfo[_loc2_];
               if(_loc4_.paused)
               {
                  this.playSound(_loc1_.name,_loc4_.volume,_loc3_.position,_loc4_.loops);
                  this.stopSndChannel(_loc1_.name,_loc3_);
               }
            }
         }
      }
      
      public function fadeSound(param1:String, param2:Number = 0, param3:Number = 1, param4:Function = null) : void
      {
         var _loc6_:Object = null;
         var _loc5_:SoundObject = this._soundsDict[param1];
         for(_loc6_ in _loc5_.channelsInfo)
         {
            TweenLite.to(_loc6_,param3,{
               "soundTransform":{"volume":param2},
               "onComplete":param4
            });
         }
      }
      
      public function muteAllSounds() : void
      {
         var _loc1_:String = null;
         this._mutedSounds = new Array();
         this._mutedVolumes = new Array();
         for(_loc1_ in this._soundsDict)
         {
            if(this.IsPlaying(_loc1_))
            {
               this._mutedSounds.push(_loc1_);
               this._mutedVolumes.push(this.getSoundVolume(_loc1_));
               this.setSoundVolume(_loc1_,0);
            }
         }
      }
      
      public function unmuteAllSounds() : void
      {
         var _loc2_:String = null;
         if(this._mutedSounds == null)
         {
            return;
         }
         var _loc1_:* = int(this._mutedSounds.length);
         while(_loc1_--)
         {
            _loc2_ = this._mutedSounds[_loc1_];
            if(this.IsPlaying(_loc2_))
            {
               this.setSoundVolume(_loc2_,this._mutedVolumes[_loc1_]);
            }
         }
         this._mutedSounds = null;
         this._mutedVolumes = null;
      }
      
      public function setSoundVolume(param1:String, param2:Number, param3:SoundChannel = null) : void
      {
         var _loc4_:SoundObject = null;
         var _loc5_:Object = null;
         if(param3)
         {
            this.setSoundVolumeChannel(param2,param3);
         }
         else
         {
            _loc4_ = this._soundsDict[param1];
            if(_loc4_ == null)
            {
               return;
            }
            for(_loc5_ in _loc4_.channelsInfo)
            {
               this.setSoundVolumeChannel(param2,_loc5_ as SoundChannel);
            }
         }
      }
      
      private function setSoundVolumeChannel(param1:Number, param2:SoundChannel) : void
      {
         var _loc3_:SoundTransform = param2.soundTransform;
         _loc3_.volume = param1;
         param2.soundTransform = _loc3_;
      }
      
      public function getSoundVolume(param1:String) : Number
      {
         var _loc3_:Object = null;
         var _loc2_:SoundObject = this._soundsDict[param1];
         var _loc4_:int = 0;
         var _loc5_:* = _loc2_.channelsInfo;
         for(_loc3_ in _loc5_)
         {
            return (_loc3_ as SoundChannel).soundTransform.volume;
         }
         return 1;
      }
      
      public function getSoundPosition(param1:String) : Number
      {
         var _loc3_:Object = null;
         var _loc2_:SoundObject = this._soundsDict[param1];
         var _loc4_:int = 0;
         var _loc5_:* = _loc2_.channelsInfo;
         for(_loc3_ in _loc5_)
         {
            return (_loc3_ as SoundChannel).position;
         }
         return 0;
      }
      
      public function getSoundDuration(param1:String) : Number
      {
         var _loc2_:SoundObject = this._soundsDict[param1];
         return _loc2_.sound.length;
      }
      
      public function IsPlaying(param1:String) : Boolean
      {
         var _loc2_:SoundObject = this._soundsDict[param1];
         var _loc3_:Boolean = false;
         if(_loc2_ != null && _loc2_.numPlays > 0)
         {
            _loc3_ = true;
         }
         return _loc3_;
      }
      
      public function toString() : String
      {
         return getQualifiedClassName(this);
      }
      
      public function TestUpdate() : void
      {
         var _loc1_:SoundObject = null;
         var _loc2_:Object = null;
         var _loc3_:SoundChannel = null;
         for each(_loc1_ in this._soundsDict)
         {
            for(_loc2_ in _loc1_.channelsInfo)
            {
               _loc3_ = _loc2_ as SoundChannel;
            }
         }
      }
   }
}

