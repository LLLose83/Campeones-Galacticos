package battlewonscreen_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol970")]
   public dynamic class goodFx_282 extends MovieClip
   {
      
      public function goodFx_282()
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

