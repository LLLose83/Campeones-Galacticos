package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol38")]
   public dynamic class EffectFxInAsset extends MovieClip
   {
      
      public var container_mc:MovieClip;
      
      public function EffectFxInAsset()
      {
         super();
         addFrameScript(0,this.frame1,34,this.frame35,44,this.frame45);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame35() : *
      {
         dispatchEvent(new Event("showNextFx"));
      }
      
      internal function frame45() : *
      {
         stop();
         dispatchEvent(new Event("fxEnd"));
      }
   }
}

