package mapreward_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol166")]
   public dynamic class itemanimation_42 extends MovieClip
   {
      
      public function itemanimation_42()
      {
         super();
         addFrameScript(0,this.frame1,15,this.frame16,20,this.frame21);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame16() : *
      {
         parent.dispatchEvent(new Event("updateItem"));
      }
      
      internal function frame21() : *
      {
         stop();
      }
   }
}

