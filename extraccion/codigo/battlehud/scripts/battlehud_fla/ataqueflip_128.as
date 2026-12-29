package battlehud_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol569")]
   public dynamic class ataqueflip_128 extends MovieClip
   {
      
      public var inner_mc:MovieClip;
      
      public var text:textoataque;
      
      public function ataqueflip_128()
      {
         super();
         addFrameScript(0,this.frame1,44,this.frame45);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame45() : *
      {
         stop();
         parent.dispatchEvent(new Event("skillFinished"));
      }
   }
}

