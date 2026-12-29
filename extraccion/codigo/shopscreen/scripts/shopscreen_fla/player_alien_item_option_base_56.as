package shopscreen_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol120")]
   public dynamic class player_alien_item_option_base_56 extends MovieClip
   {
      
      public var levelInfo:MovieClip;
      
      public var description:MovieClip;
      
      public var icon_container:MovieClip;
      
      public var cost:MovieClip;
      
      public function player_alien_item_option_base_56()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,2,this.frame3,10,this.frame11,17,this.frame18);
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
      
      internal function frame11() : *
      {
         stop();
      }
      
      internal function frame18() : *
      {
         stop();
         dispatchEvent(new Event("outEnd"));
      }
   }
}

