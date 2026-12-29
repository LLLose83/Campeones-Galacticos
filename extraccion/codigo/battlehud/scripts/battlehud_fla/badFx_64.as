package battlehud_fla
{
   import flash.display.MovieClip;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol872")]
   public dynamic class badFx_64 extends MovieClip
   {
      
      public function badFx_64()
      {
         super();
         addFrameScript(26,this.frame27);
      }
      
      internal function frame27() : *
      {
         stop();
         MovieClip(parent).gotoAndStop("idle");
      }
   }
}

