package
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol4")]
   public dynamic class Alien2MarkerAsset extends MovieClip
   {
      
      public function Alien2MarkerAsset()
      {
         super();
         addFrameScript(0,this.frame1,10,this.frame11,19,this.frame20);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame11() : *
      {
         stop();
         dispatchEvent(new Event("wristInOver"));
      }
      
      internal function frame20() : *
      {
         stop();
         dispatchEvent(new Event("wristOutOver"));
      }
   }
}

