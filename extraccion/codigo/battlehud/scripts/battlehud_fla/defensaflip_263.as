package battlehud_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol607")]
   public dynamic class defensaflip_263 extends MovieClip
   {
      
      public var inner_mc:MovieClip;
      
      public var text:textoDefense;
      
      public function defensaflip_263()
      {
         super();
         addFrameScript(0,this.frame1,43,this.frame44);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame44() : *
      {
         stop();
         parent.dispatchEvent(new Event("skillFinished"));
      }
   }
}

