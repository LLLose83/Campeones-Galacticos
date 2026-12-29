package battlehud_fla
{
   import flash.display.MovieClip;
   import flash.events.Event;
   
   [Embed(source="/_assets/assets.swf", symbol="symbol831")]
   public dynamic class player_menu_option_base_defense_41 extends MovieClip
   {
      
      public var icon_container:MovieClip;
      
      public var cost:MovieClip;
      
      public var optionLabel:MovieClip;
      
      public function player_menu_option_base_defense_41()
      {
         super();
         addFrameScript(0,this.frame1,1,this.frame2,2,this.frame3,8,this.frame9,13,this.frame14);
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
      
      internal function frame9() : *
      {
         stop();
      }
      
      internal function frame14() : *
      {
         stop();
         dispatchEvent(new Event("outEnd"));
      }
   }
}

