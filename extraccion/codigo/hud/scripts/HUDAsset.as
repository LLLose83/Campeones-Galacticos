package
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol43")]
   public dynamic class HUDAsset extends MovieClip
   {
      
      public var exit_btn:ExitBtnHud;
      
      public var BattleHUDContainer:MovieClip;
      
      public var sound_btn:SoundBtn;
      
      public function HUDAsset()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         stop();
      }
   }
}

