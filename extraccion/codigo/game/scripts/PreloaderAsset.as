package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol215")]
   public dynamic class PreloaderAsset extends MovieClip
   {
      
      public var progress_mc:MovieClip;
      
      public function PreloaderAsset()
      {
         super();
         addFrameScript(0,this.frame1,13,this.frame14);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame14() : *
      {
         stop();
         dispatchEvent(new Event("AnimationEnd"));
      }
   }
}

