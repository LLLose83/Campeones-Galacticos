package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol57")]
   public dynamic class Alien1MarkerAsset extends MovieClip
   {
      
      public var wrist:MovieClip;
      
      public function Alien1MarkerAsset()
      {
         super();
         addFrameScript(0,this.frame1,13,this.frame14,23,this.frame24);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame14() : *
      {
         stop();
         dispatchEvent(new Event("wristInOver"));
      }
      
      internal function frame24() : *
      {
         stop();
         dispatchEvent(new Event("wristOutOver"));
      }
   }
}

