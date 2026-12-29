package battlehud_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol930")]
   public dynamic class Item_btn_85 extends MovieClip
   {
      
      public var textContainer:ItembtnText;
      
      public var hitArea_mc:MovieClip;
      
      public function Item_btn_85()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,2,this.frame3,12,this.frame13,19,this.frame20);
      }
      
      internal function frame1() : *
      {
         stop();
      }
      
      internal function frame2() : *
      {
         stop();
      }
      
      internal function frame3() : *
      {
         stop();
      }
      
      internal function frame13() : *
      {
         stop();
         dispatchEvent(new Event("overEnd"));
      }
      
      internal function frame20() : *
      {
         stop();
         dispatchEvent(new Event("outEnd"));
      }
   }
}

