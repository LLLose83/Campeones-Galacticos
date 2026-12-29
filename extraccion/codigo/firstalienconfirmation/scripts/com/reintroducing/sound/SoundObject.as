package com.reintroducing.sound
{
   import flash.media.Sound;
   import flash.utils.Dictionary;
   
   public class SoundObject
   {
      
      public var name:String = "";
      
      public var sound:Sound = null;
      
      public var channelsInfo:Dictionary = new Dictionary();
      
      public var numPlays:int = 0;
      
      public var paused:Boolean = false;
      
      public function SoundObject(param1:String, param2:Sound, param3:Dictionary = null, param4:int = 0, param5:Boolean = false)
      {
         super();
         this.name = param1;
         this.sound = param2;
         this.channelsInfo = param3 ? param3 : new Dictionary(true);
         this.numPlays = param4;
         this.paused = param5;
      }
   }
}

