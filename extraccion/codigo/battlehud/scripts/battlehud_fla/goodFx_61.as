package battlehud_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol871")]
   public dynamic class goodFx_61 extends MovieClip
   {
      
      public function goodFx_61()
      {
         super();
         addFrameScript(33,this.frame34);
      }
      
      internal function frame34() : *
      {
         stop();
         MovieClip(parent).gotoAndStop("idle");
      }
   }
}

