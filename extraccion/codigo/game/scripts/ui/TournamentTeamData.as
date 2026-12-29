package ui
{
   public class TournamentTeamData
   {
      
      public static const WINNER:int = 1;
      
      public static const LOSER:int = 2;
      
      public static const PLAYER:int = 3;
      
      public static const STATE_ALIVE:int = 1;
      
      public static const STATE_DEAD:int = 2;
      
      public var leaderID:String;
      
      public var watchID:String;
      
      public var type:int;
      
      public var state:int;
      
      public function TournamentTeamData()
      {
         super();
         this.state = STATE_ALIVE;
      }
      
      public function clone() : TournamentTeamData
      {
         var _loc1_:TournamentTeamData = null;
         _loc1_ = new TournamentTeamData();
         _loc1_.leaderID = this.leaderID;
         _loc1_.watchID = this.watchID;
         _loc1_.type = this.type;
         _loc1_.state = this.state;
         return _loc1_;
      }
   }
}

