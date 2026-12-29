package trainaliensscreen_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol1028")]
   public dynamic class goodFx_308 extends MovieClip
   {
      
      public function goodFx_308()
      {
         super();
         addFrameScript(37,this.frame38);
      }
      
      internal function frame38() : *
      {
         stop();
         MovieClip(parent).gotoAndStop("idle");
      }
   }
}

